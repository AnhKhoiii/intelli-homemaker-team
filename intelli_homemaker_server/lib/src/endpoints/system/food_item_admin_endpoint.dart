import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/system/food_item_service.dart';
import 'package:serverpod/serverpod.dart';

/// API quản trị danh mục thực phẩm: thêm, sửa, xóa.
///
/// Chỉ người dùng có scope [Scope.admin] mới gọi được; người dùng thường chỉ
/// đọc qua `FoodItemEndpoint`. Gán quyền admin cho một tài khoản bằng
/// `AuthServices.instance.authUsers.update(session, authUserId: ..., scopes: {Scope.admin})`.
class FoodItemAdminEndpoint extends Endpoint {
  final FoodItemService _foods = FoodItemService();
  final ImageService _images = ImageService();

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  Future<FoodItem> create(
    Session session,
    String name, {
    String? description,
  }) {
    return _foods.create(session, name: name, description: description);
  }

  /// Thay thế tên và mô tả của thực phẩm [id].
  Future<FoodItem> update(
    Session session,
    UuidValue id,
    String name, {
    String? description,
  }) {
    return _foods.update(
      session,
      id: id,
      name: name,
      description: description,
    );
  }

  /// Xóa thực phẩm và mọi version ảnh của nó.
  ///
  /// Ảnh chỉ bị xóa khi thực phẩm đã xóa thành công; nếu bị chặn (đang được
  /// dùng) thì ảnh được giữ nguyên.
  Future<void> delete(Session session, UuidValue id) async {
    await _foods.delete(session, id);
    try {
      await _images.deleteAll(session, ImagePaths.foodItem(id));
    } catch (e) {
      session.log(
        'Đã xóa thực phẩm $id nhưng không xóa được ảnh: $e',
        level: LogLevel.warning,
      );
    }
  }
}
