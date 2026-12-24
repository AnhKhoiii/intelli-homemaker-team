import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show UuidValue;

import '../data/admin_repositories.dart';
import '../domain/admin_errors.dart';
import '../domain/admin_item.dart';

/// Ảnh thực phẩm và danh mục: tải có nhớ tạm, kiểm tra rồi mới đẩy lên.
class AdminImageService {
  AdminImageService(this._repository);

  final AdminImageRepository _repository;

  /// Nhớ tạm theo `food:<uuid>` hoặc `category:<uuid>` để mỗi dòng danh sách
  /// chỉ gọi server một lần, không tải lại mỗi lần dựng lại giao diện.
  final Map<String, Future<Uint8List?>> _cache = {};

  String _key(AdminImageKind kind, UuidValue id) => '${kind.name}:${id.uuid}';

  /// Ảnh mới nhất, hoặc `null` nếu chưa có hoặc chưa kết nối.
  Future<Uint8List?> load(AdminImageKind kind, UuidValue id) async {
    if (!_repository.isAvailable) return null;
    final key = _key(kind, id);
    try {
      return await _cache.putIfAbsent(key, () => _repository.fetch(kind, id));
    } catch (_) {
      _cache.remove(key);
      return null;
    }
  }

  void invalidate(AdminImageKind kind, UuidValue? id) {
    if (id != null) _cache.remove(_key(kind, id));
  }

  Future<void> remove(AdminImageKind kind, UuidValue id) =>
      _repository.remove(kind, id);

  /// Đẩy [bytes] lên theo [id] của bản ghi vừa lưu. Không làm gì nếu không có
  /// ảnh. Lỗi được gói thành [ImageUploadFailure] để báo rõ là bản ghi đã được
  /// lưu, chỉ riêng ảnh chưa lên.
  Future<void> save(
    AdminImageKind kind,
    UuidValue? id,
    Uint8List? bytes,
  ) async {
    if (bytes == null) return;
    final what = kind.label;
    if (id == null) {
      throw ImageUploadFailure('Không lấy được id của $what để tải ảnh lên.');
    }
    if (bytes.lengthInBytes > adminMaxImageBytes) {
      throw ImageUploadFailure('Đã lưu $what nhưng ảnh vượt quá 2MB.');
    }
    try {
      await _repository.upload(kind, id, bytes);
    } catch (e) {
      throw ImageUploadFailure('Đã lưu $what nhưng tải ảnh lên thất bại: $e');
    }
  }
}
