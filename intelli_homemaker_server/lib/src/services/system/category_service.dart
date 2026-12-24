import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ danh mục thực phẩm ([Category]) và liên kết ([CategoryFoodItem]).
///
/// Service không kiểm tra quyền; endpoint quyết định ai được gọi hàm ghi.
class CategoryService {
  static const int maxNameLength = 100;
  static const int maxDescriptionLength = 1000;

  Future<Category?> getById(Session session, UuidValue id) {
    return Category.db.findById(session, id);
  }

  /// Tìm danh mục theo tên (không phân biệt hoa thường và dấu tiếng Việt).
  Future<List<Category>> search(
    Session session, {
    String? nameQuery,
    int? limit,
    int? offset,
  }) async {
    final query = nameQuery?.trim() ?? '';
    final pageSize = PaginationHelper.limit(limit);
    final start = PaginationHelper.offset(offset);

    if (query.isEmpty) {
      return Category.db.find(
        session,
        orderBy: (t) => t.name,
        limit: pageSize,
        offset: start,
      );
    }

    final all = await Category.db.find(session, orderBy: (t) => t.name);
    return all
        .where((c) => StringHelper.containsNormalized(c.name, query))
        .skip(start)
        .take(pageSize)
        .toList();
  }

  Future<Category> create(
    Session session, {
    required String name,
    String? description,
  }) async {
    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);
    await _ensureNameAvailable(session, cleanName);

    return Category.db.insertRow(
      session,
      Category(name: cleanName, description: cleanDescription),
    );
  }

  Future<Category> update(
    Session session, {
    required UuidValue id,
    required String name,
    String? description,
  }) async {
    final category = await Category.db.findById(session, id);
    if (category == null) {
      throw const NotFoundException('Danh mục không tồn tại.');
    }

    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);
    await _ensureNameAvailable(session, cleanName, exceptId: id);

    return Category.db.updateRow(
      session,
      category.copyWith(name: cleanName, description: cleanDescription),
      columns: (t) => [t.name, t.description],
    );
  }

  Future<void> delete(Session session, UuidValue id) async {
    final category = await Category.db.findById(session, id);
    if (category == null) {
      throw const NotFoundException('Danh mục không tồn tại.');
    }

    try {
      await Category.db.deleteRow(session, category);
    } on DatabaseException catch (e) {
      session.log(
        'Không xóa được danh mục $id: $e',
        level: LogLevel.warning,
      );
      throw const ConflictException(
        'Danh mục đang có thực phẩm liên kết nên chưa thể xóa.',
      );
    }
  }

  /// Lấy danh sách thực phẩm thuộc một danh mục.
  Future<List<FoodItem>> listFoodItems(
    Session session,
    UuidValue categoryId,
  ) async {
    final category = await Category.db.findById(session, categoryId);
    if (category == null) {
      throw const NotFoundException('Danh mục không tồn tại.');
    }

    final links = await CategoryFoodItem.db.find(
      session,
      where: (t) => t.categoryId.equals(categoryId),
      include: CategoryFoodItem.include(foodItem: FoodItem.include()),
      orderBy: (t) => t.createdAt,
    );

    return [
      for (final link in links)
        if (link.foodItem != null) link.foodItem!,
    ];
  }

  /// Lấy danh sách danh mục của một thực phẩm.
  Future<List<Category>> listCategoriesForFoodItem(
    Session session,
    UuidValue foodItemId,
  ) async {
    final food = await FoodItem.db.findById(session, foodItemId);
    if (food == null) {
      throw const NotFoundException('Thực phẩm không tồn tại.');
    }

    final links = await CategoryFoodItem.db.find(
      session,
      where: (t) => t.foodItemId.equals(foodItemId),
      include: CategoryFoodItem.include(category: Category.include()),
      orderBy: (t) => t.createdAt,
    );

    return [
      for (final link in links)
        if (link.category != null) link.category!,
    ];
  }

  /// Gán thực phẩm vào danh mục (Idempotent: đã gán rồi thì trả lại bản ghi cũ).
  Future<CategoryFoodItem> assignFoodItem(
    Session session, {
    required UuidValue categoryId,
    required UuidValue foodItemId,
  }) async {
    final category = await Category.db.findById(session, categoryId);
    if (category == null) {
      throw const NotFoundException('Danh mục không tồn tại.');
    }

    final food = await FoodItem.db.findById(session, foodItemId);
    if (food == null) {
      throw const NotFoundException('Thực phẩm không tồn tại.');
    }

    final existing = await CategoryFoodItem.db.findFirstRow(
      session,
      where: (t) =>
          t.categoryId.equals(categoryId) & t.foodItemId.equals(foodItemId),
    );
    if (existing != null) return existing;

    return CategoryFoodItem.db.insertRow(
      session,
      CategoryFoodItem(categoryId: categoryId, foodItemId: foodItemId),
    );
  }

  /// Gỡ thực phẩm khỏi danh mục. Trả về `true` nếu có bản ghi bị xóa.
  Future<bool> removeFoodItem(
    Session session, {
    required UuidValue categoryId,
    required UuidValue foodItemId,
  }) async {
    final removed = await CategoryFoodItem.db.deleteWhere(
      session,
      where: (t) =>
          t.categoryId.equals(categoryId) & t.foodItemId.equals(foodItemId),
    );
    return removed.isNotEmpty;
  }

  Future<void> _ensureNameAvailable(
    Session session,
    String name, {
    UuidValue? exceptId,
  }) async {
    final all = await Category.db.find(session);
    final taken = all.any(
      (c) =>
          c.id?.uuid != exceptId?.uuid &&
          StringHelper.equalsNormalized(c.name, name),
    );
    if (taken) {
      throw const ConflictException('Đã có danh mục với tên này.');
    }
  }

  String _validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Tên danh mục không được để trống.');
    }
    if (trimmed.length > maxNameLength) {
      throw const ValidationException(
        'Tên danh mục tối đa $maxNameLength ký tự.',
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
