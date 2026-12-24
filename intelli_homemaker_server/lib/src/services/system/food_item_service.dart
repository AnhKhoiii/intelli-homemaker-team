import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ danh mục thực phẩm dùng chung ([FoodItem]).
///
/// Service không kiểm tra quyền; endpoint quyết định ai được gọi hàm ghi.
class FoodItemService {
  static const int maxNameLength = 200;
  static const int maxDescriptionLength = 1000;

  Future<FoodItem?> getById(Session session, UuidValue id) {
    return FoodItem.db.findById(session, id);
  }

  /// Tìm theo tên, sắp xếp theo tên.
  ///
  /// So khớp không phân biệt hoa thường và dấu tiếng Việt (dùng
  /// [StringHelper]), ví dụ "ca" khớp "Cá hồi". Database không có hàm bỏ dấu
  /// nên khi có [nameQuery], việc lọc và phân trang được làm trong bộ nhớ trên
  /// toàn bộ danh mục. Khi không có [nameQuery], phân trang do database làm.
  Future<List<FoodItem>> search(
    Session session, {
    String? nameQuery,
    int? limit,
    int? offset,
  }) async {
    final query = nameQuery?.trim() ?? '';
    final pageSize = PaginationHelper.limit(limit);
    final start = PaginationHelper.offset(offset);

    if (query.isEmpty) {
      return FoodItem.db.find(
        session,
        orderBy: (t) => t.name,
        limit: pageSize,
        offset: start,
      );
    }

    final all = await FoodItem.db.find(session, orderBy: (t) => t.name);
    return all
        .where((f) => StringHelper.containsNormalized(f.name, query))
        .skip(start)
        .take(pageSize)
        .toList();
  }

  /// Tạo thực phẩm mới. Tên không được trùng (không phân biệt hoa thường và
  /// dấu) với thực phẩm đã có.
  Future<FoodItem> create(
    Session session, {
    required String name,
    String? description,
  }) async {
    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);
    await _ensureNameAvailable(session, cleanName);

    return FoodItem.db.insertRow(
      session,
      FoodItem(name: cleanName, description: cleanDescription),
    );
  }

  /// Cập nhật tên và mô tả (thay thế cả hai giá trị).
  Future<FoodItem> update(
    Session session, {
    required UuidValue id,
    required String name,
    String? description,
  }) async {
    final food = await FoodItem.db.findById(session, id);
    if (food == null) throw const NotFoundException('Thực phẩm không tồn tại.');

    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);
    await _ensureNameAvailable(session, cleanName, exceptId: id);

    return FoodItem.db.updateRow(
      session,
      food.copyWith(name: cleanName, description: cleanDescription),
      columns: (t) => [t.name, t.description],
    );
  }

  /// Xóa thực phẩm.
  ///
  /// Nếu thực phẩm đang được tham chiếu (tủ lạnh, danh mục) database từ chối
  /// xóa; khi đó ném [ConflictException]. Công thức nấu ăn lưu bản chụp thực
  /// phẩm trong JSON nên không chặn việc xóa và giữ nguyên tên cũ.
  Future<void> delete(Session session, UuidValue id) async {
    final food = await FoodItem.db.findById(session, id);
    if (food == null) throw const NotFoundException('Thực phẩm không tồn tại.');

    try {
      await FoodItem.db.deleteRow(session, food);
    } on DatabaseException catch (e) {
      session.log(
        'Không xóa được thực phẩm $id: $e',
        level: LogLevel.warning,
      );
      throw const ConflictException(
        'Thực phẩm đang được sử dụng nên chưa thể xóa.',
      );
    }
  }

  /// Chặn tên trùng. Không có unique index ở database (không đổi schema được)
  /// nên hai request đồng thời vẫn có thể tạo trùng; chấp nhận được vì chỉ
  /// admin gọi.
  Future<void> _ensureNameAvailable(
    Session session,
    String name, {
    UuidValue? exceptId,
  }) async {
    final all = await FoodItem.db.find(session);
    final taken = all.any(
      (f) =>
          f.id?.uuid != exceptId?.uuid &&
          StringHelper.equalsNormalized(f.name, name),
    );
    if (taken) {
      throw const ConflictException('Đã có thực phẩm với tên này.');
    }
  }

  String _validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Tên thực phẩm không được để trống.');
    }
    if (trimmed.length > maxNameLength) {
      throw const ValidationException(
        'Tên thực phẩm tối đa $maxNameLength ký tự.',
      );
    }
    return trimmed;
  }

  String? _validateDescription(String? description) {
    final trimmed = description?.trim();
    if (trimmed != null && trimmed.length > maxDescriptionLength) {
      throw const ValidationException(
        'Mô tả tối đa $maxDescriptionLength ký tự.',
      );
    }
    return trimmed;
  }
}
