import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:intelli_homemaker_server/src/services/system/category_service.dart';
import 'package:serverpod/serverpod.dart';

/// API danh mục thực phẩm. Người dùng thường chỉ được đọc.
class CategoryEndpoint extends Endpoint {
  static const int _maxQueryLength = 100;

  final CategoryService _categories = CategoryService();

  @override
  bool get requireLogin => true;

  Future<Category> getById(Session session, UuidValue id) async {
    final category = await _categories.getById(session, id);
    if (category == null) {
      throw const NotFoundException('Danh mục không tồn tại.');
    }
    return category;
  }

  /// Tìm danh mục theo tên. [limit] mặc định 20, tối đa 100.
  Future<List<Category>> search(
    Session session, {
    String? query,
    int? limit,
    int? offset,
  }) async {
    if (query != null && query.length > _maxQueryLength) {
      throw const ValidationException(
        'Từ khóa tìm kiếm tối đa $_maxQueryLength ký tự.',
      );
    }
    return _categories.search(
      session,
      nameQuery: query,
      limit: limit,
      offset: offset,
    );
  }

  /// Danh sách thực phẩm thuộc một danh mục.
  Future<List<FoodItem>> listFoodItems(
    Session session,
    UuidValue categoryId,
  ) {
    return _categories.listFoodItems(session, categoryId);
  }

  /// Danh sách danh mục của một thực phẩm.
  Future<List<Category>> listCategoriesForFoodItem(
    Session session,
    UuidValue foodItemId,
  ) {
    return _categories.listCategoriesForFoodItem(session, foodItemId);
  }
}
