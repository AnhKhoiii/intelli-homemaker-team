import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:intelli_homemaker_server/src/services/system/category_service.dart';
import 'package:serverpod/serverpod.dart';

/// API quản trị danh mục thực phẩm: thêm, sửa, xóa và gán/gỡ thực phẩm.
/// Chỉ người dùng có scope [Scope.admin] mới gọi được.
class CategoryAdminEndpoint extends Endpoint {
  final CategoryService _categories = CategoryService();
  final ImageService _images = ImageService();

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  Future<Category> create(
    Session session,
    String name, {
    String? description,
  }) {
    return _categories.create(
      session,
      name: name,
      description: description,
    );
  }

  Future<Category> update(
    Session session,
    UuidValue id,
    String name, {
    String? description,
  }) {
    return _categories.update(
      session,
      id: id,
      name: name,
      description: description,
    );
  }

  /// Xóa danh mục và mọi version ảnh của nó.
  ///
  /// Ảnh chỉ bị xóa khi danh mục đã xóa thành công; nếu bị chặn (còn thực phẩm
  /// liên kết) thì ảnh được giữ nguyên.
  Future<void> delete(Session session, UuidValue id) async {
    await _categories.delete(session, id);
    try {
      await _images.deleteAll(session, ImagePaths.category(id));
    } catch (e) {
      session.log(
        'Đã xóa danh mục $id nhưng không xóa được ảnh: $e',
        level: LogLevel.warning,
      );
    }
  }

  Future<CategoryFoodItem> assignFoodItem(
    Session session,
    UuidValue categoryId,
    UuidValue foodItemId,
  ) {
    return _categories.assignFoodItem(
      session,
      categoryId: categoryId,
      foodItemId: foodItemId,
    );
  }

  Future<void> removeFoodItem(
    Session session,
    UuidValue categoryId,
    UuidValue foodItemId,
  ) async {
    final removed = await _categories.removeFoodItem(
      session,
      categoryId: categoryId,
      foodItemId: foodItemId,
    );
    if (!removed) {
      throw const NotFoundException('Thực phẩm không nằm trong danh mục này.');
    }
  }
}
