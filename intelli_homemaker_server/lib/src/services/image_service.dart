import 'dart:math' as math;
import 'dart:typed_data';

import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Quy ước đường dẫn ảnh trong storage [ImageService.storageId].
///
/// Mỗi ảnh nằm ở `<prefix>/<version>`, ví dụ `FoodItem/<uuid>/3`. Prefix chỉ
/// được tạo từ các hàm dưới đây (uuid hoặc số nguyên) nên không chứa ký tự
/// đặc biệt của LIKE.
abstract final class ImagePaths {
  static String foodItem(UuidValue id) => 'FoodItem/${id.uuid}';

  static String category(UuidValue id) => 'Category/${id.uuid}';

  /// Avatar của [AppUser] có id [appUserId].
  static String userAvatar(int appUserId) => 'User/Avatar/$appUserId';

  /// Ảnh công thức [MealRecipe] có id [recipeId].
  static String mealRecipe(UuidValue recipeId) => 'MealRecipe/${recipeId.uuid}';
}

/// Lưu ảnh vào `DatabaseCloudStorage('datacloud')`, có đánh version.
///
/// - Mỗi lần lưu tạo một version mới (`max + 1`, bắt đầu từ 1).
/// - Khi đọc, lấy version lớn nhất trong các path trùng prefix.
/// - Chỉ giữ [maxVersions] version mới nhất; version cũ hơn bị xóa khi lưu
///   version mới.
/// - Xóa là xóa toàn bộ version của prefix.
///
/// Service không kiểm tra quyền hay sự tồn tại của tài nguyên gốc; endpoint làm
/// việc đó. Service chỉ bảo vệ dữ liệu ảnh (kích thước, định dạng).
class ImageService {
  /// Id storage đăng ký trong `server.dart`.
  static const String storageId = 'datacloud';

  /// Dung lượng ảnh tối đa: 2 MiB.
  static const int maxImageBytes = 2 * 1024 * 1024;

  /// Số version tối đa giữ lại cho mỗi prefix.
  static const int maxVersions = 5;

  /// Lưu [data] thành version mới của [prefix]; trả về path đã lưu.
  ///
  /// Sau khi lưu, các version cũ vượt quá [maxVersions] bị xóa.
  ///
  Future<String> saveNewVersion(
    Session session, {
    required String prefix,
    required ByteData data,
  }) async {
    _validate(data);

    late String path;
    while (true) {
      final versions = await _listVersions(session, prefix);
      final next = versions.isEmpty
          ? 1
          : versions.map((v) => v.version).reduce(math.max) + 1;
      path = '$prefix/$next';
      try {
        await session.storage.storeFile(
          storageId: storageId,
          path: path,
          byteData: data,
          options: const StoreFileOptions(preventOverwrite: true),
        );
        break;
      } on CloudStorageFileAlreadyExistsException {
        continue;
      }
    }

    final all = await _listVersions(session, prefix)
      ..sort((a, b) => b.version.compareTo(a.version));
    for (final old in all.skip(maxVersions)) {
      await session.storage.deleteFile(storageId: storageId, path: old.path);
    }
    return path;
  }

  /// Nội dung ảnh ở version lớn nhất của [prefix]; `null` nếu chưa có ảnh nào.
  Future<ByteData?> loadLatest(Session session, String prefix) async {
    final path = await latestPath(session, prefix);
    if (path == null) return null;
    return session.storage.retrieveFile(storageId: storageId, path: path);
  }

  /// Path có version lớn nhất của [prefix]; `null` nếu chưa có ảnh nào.
  Future<String?> latestPath(Session session, String prefix) async {
    final versions = await _listVersions(session, prefix);
    if (versions.isEmpty) return null;
    versions.sort((a, b) => b.version.compareTo(a.version));
    return versions.first.path;
  }

  /// Xóa mọi version của [prefix]; trả về số ảnh đã xóa (0 nếu không có).
  Future<int> deleteAll(Session session, String prefix) async {
    final versions = await _listVersions(session, prefix);
    for (final v in versions) {
      await session.storage.deleteFile(storageId: storageId, path: v.path);
    }
    return versions.length;
  }

  /// Liệt kê path theo prefix bằng SQL để không tải nội dung ảnh (bytea).
  Future<List<({String path, int version})>> _listVersions(
    Session session,
    String prefix,
  ) async {
    final rows = await session.db.unsafeQuery(
      'SELECT "path" FROM serverpod_cloud_storage '
      'WHERE "storageId" = @storageId AND "path" LIKE @pattern',
      parameters: QueryParameters.named({
        'storageId': storageId,
        'pattern': '$prefix/%',
      }),
    );

    final versions = <({String path, int version})>[];
    for (final row in rows) {
      final path = row.toColumnMap()['path'] as String;
      // Chỉ nhận path dạng `<prefix>/<số>`; bỏ qua path sâu hơn hoặc lạ.
      final version = int.tryParse(path.substring(prefix.length + 1));
      if (version != null) versions.add((path: path, version: version));
    }
    return versions;
  }

  void _validate(ByteData data) {
    final length = data.lengthInBytes;
    if (length == 0) {
      throw const ValidationException('Ảnh không được để trống.');
    }
    if (length > maxImageBytes) {
      throw const ValidationException('Ảnh tối đa 2MB.');
    }
    if (!_isSupportedImage(data)) {
      throw const ValidationException(
        'Chỉ hỗ trợ ảnh PNG, JPEG, WebP hoặc GIF.',
      );
    }
  }

  /// Kiểm tra magic bytes của PNG, JPEG, GIF, WebP.
  bool _isSupportedImage(ByteData data) {
    final b = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

    bool startsWith(List<int> sig, [int offset = 0]) {
      if (b.length < offset + sig.length) return false;
      for (var i = 0; i < sig.length; i++) {
        if (b[offset + i] != sig[i]) return false;
      }
      return true;
    }

    return startsWith(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) ||
        startsWith(const [0xFF, 0xD8, 0xFF]) ||
        startsWith(const [0x47, 0x49, 0x46, 0x38, 0x37, 0x61]) ||
        startsWith(const [0x47, 0x49, 0x46, 0x38, 0x39, 0x61]) ||
        (startsWith(const [0x52, 0x49, 0x46, 0x46]) &&
            startsWith(const [0x57, 0x45, 0x42, 0x50], 8));
  }
}
