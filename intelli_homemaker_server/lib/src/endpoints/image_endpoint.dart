import 'dart:typed_data';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:intelli_homemaker_server/src/services/system/category_service.dart';
import 'package:intelli_homemaker_server/src/services/system/food_item_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API xử lý ảnh (lưu trong storage `datacloud`).
///
/// Đường dẫn ảnh: `<Type>/<id>/<version>`
/// - Ảnh thực phẩm:  `FoodItem/<uuid>/<version>`   (chỉ admin)
/// - Ảnh danh mục:   `Category/<uuid>/<version>`   (chỉ admin)
/// - Avatar cá nhân: `User/Avatar/<appUserId>/<version>` (chính chủ)
///
/// Mỗi lần tạo sinh một version mới và chỉ giữ 5 version mới nhất; "sửa ảnh"
/// do client thực hiện bằng cách tạo ảnh mới (hoặc xóa rồi tạo). Xóa sẽ xóa mọi
/// version. Xóa thực phẩm hoặc danh mục cũng xóa mọi version ảnh của nó. Ảnh tối đa 2MB
/// (xem `maxRequestSize` trong config để request đủ lớn).
///
/// `getFoodItemImage` / `getCategoryImage` / `getUserAvatar` đọc ảnh version mới
/// nhất, trả về `null` nếu chưa có; ai đăng nhập cũng đọc được, không cần admin.
class ImageEndpoint extends Endpoint {
  final ImageService _images = ImageService();
  final FoodItemService _foods = FoodItemService();
  final CategoryService _categories = CategoryService();
  final AppUserService _appUsers = AppUserService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final MealRecipeService _recipes = MealRecipeService();

  @override
  bool get requireLogin => true;

  @override
  bool get logSessions => false;

  // --- FoodItem (admin) -----------------------------------------------------

  /// Thêm ảnh (version mới) cho thực phẩm; trả về path đã lưu.
  Future<String> createFoodItemImage(
    Session session,
    UuidValue foodItemId,
    ByteData data,
  ) async {
    _requireAdmin(session);
    if (await _foods.getById(session, foodItemId) == null) {
      throw const NotFoundException('Thực phẩm không tồn tại.');
    }
    return _images.saveNewVersion(
      session,
      prefix: ImagePaths.foodItem(foodItemId),
      data: data,
    );
  }

  /// Xóa mọi version ảnh của thực phẩm; trả về số ảnh đã xóa.
  ///
  /// Không yêu cầu thực phẩm còn tồn tại để dọn được ảnh mồ côi.
  Future<int> deleteFoodItemImage(Session session, UuidValue foodItemId) async {
    _requireAdmin(session);
    return _images.deleteAll(session, ImagePaths.foodItem(foodItemId));
  }

  /// Ảnh version mới nhất của thực phẩm; `null` nếu chưa có ảnh. Ai đăng nhập
  /// cũng đọc được (khớp quyền đọc của `FoodItemEndpoint`).
  Future<ByteData?> getFoodItemImage(Session session, UuidValue foodItemId) {
    return _images.loadLatest(session, ImagePaths.foodItem(foodItemId));
  }

  // --- Category (admin) -----------------------------------------------------

  /// Thêm ảnh (version mới) cho danh mục; trả về path đã lưu.
  Future<String> createCategoryImage(
    Session session,
    UuidValue categoryId,
    ByteData data,
  ) async {
    _requireAdmin(session);
    if (await _categories.getById(session, categoryId) == null) {
      throw const NotFoundException('Danh mục không tồn tại.');
    }
    return _images.saveNewVersion(
      session,
      prefix: ImagePaths.category(categoryId),
      data: data,
    );
  }

  /// Xóa mọi version ảnh của danh mục; trả về số ảnh đã xóa.
  Future<int> deleteCategoryImage(Session session, UuidValue categoryId) async {
    _requireAdmin(session);
    return _images.deleteAll(session, ImagePaths.category(categoryId));
  }

  /// Ảnh version mới nhất của danh mục; `null` nếu chưa có ảnh. Ai đăng nhập
  /// cũng đọc được (khớp quyền đọc của `CategoryEndpoint`).
  Future<ByteData?> getCategoryImage(Session session, UuidValue categoryId) {
    return _images.loadLatest(session, ImagePaths.category(categoryId));
  }

  // --- Avatar (chính chủ) ---------------------------------------------------

  /// Thêm avatar (version mới) cho người gọi; trả về path đã lưu.
  Future<String> createUserAvatar(Session session, ByteData data) async {
    final me = await _currentAppUser(session);
    return _images.saveNewVersion(
      session,
      prefix: ImagePaths.userAvatar(me.id!),
      data: data,
    );
  }

  /// Xóa mọi version avatar của người gọi; trả về số ảnh đã xóa.
  Future<int> deleteUserAvatar(Session session) async {
    final me = await _currentAppUser(session);
    return _images.deleteAll(session, ImagePaths.userAvatar(me.id!));
  }

  /// Avatar version mới nhất; `null` nếu chưa có ảnh.
  ///
  /// [appUserId] xác định người dùng cần xem (ví dụ thành viên khác trong gia đình).
  /// Avatar không phải dữ liệu nhạy cảm nên ai đăng nhập cũng xem được.
  Future<ByteData?> getUserAvatar(Session session, int appUserId) async {
    return _images.loadLatest(session, ImagePaths.userAvatar(appUserId));
  }

  /// Avatar của chính người gọi.
  Future<ByteData?> getMyAvatar(Session session) async {
    final me = await _currentAppUser(session);
    return getUserAvatar(session, me.id!);
  }

  // --- MealRecipe -----------------------------------------------------------

  /// Thêm ảnh (version mới) cho công thức nấu ăn; chỉ chủ sở hữu hoặc Admin.
  Future<String> createMealRecipeImage(
    Session session,
    UuidValue recipeId,
    ByteData data,
  ) async {
    final me = await _currentAppUser(session);
    final recipe = await _recipes.getById(session, recipeId);
    if (recipe == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }
    if (!_isAdmin(session) && recipe.creatorId != me.id) {
      throw const ForbiddenException(
        'Bạn không có quyền chỉnh sửa ảnh công thức này.',
      );
    }
    return _images.saveNewVersion(
      session,
      prefix: ImagePaths.mealRecipe(recipeId),
      data: data,
    );
  }

  /// Xóa mọi version ảnh của công thức; chỉ chủ sở hữu hoặc Admin.
  Future<int> deleteMealRecipeImage(Session session, UuidValue recipeId) async {
    final me = await _currentAppUser(session);
    final recipe = await _recipes.getById(session, recipeId);
    if (recipe == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }
    if (!_isAdmin(session) && recipe.creatorId != me.id) {
      throw const ForbiddenException(
        'Bạn không có quyền xóa ảnh công thức này.',
      );
    }
    return _images.deleteAll(session, ImagePaths.mealRecipe(recipeId));
  }

  /// Lấy ảnh mới nhất của công thức; trả về null nếu chưa có ảnh.
  Future<ByteData?> getMealRecipeImage(
    Session session,
    UuidValue recipeId,
  ) async {
    final me = await _currentAppUser(session);
    final recipe = await _recipes.getById(session, recipeId);
    if (recipe == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }
    final allowed = await _recipes.canRead(
      session,
      recipe,
      appUserId: me.id!,
      isAdmin: _isAdmin(session),
      familyGroups: _familyGroups,
    );
    if (!allowed) {
      throw const ForbiddenException(
        'Bạn không có quyền xem ảnh công thức này.',
      );
    }
    final path = await _images.latestPath(
      session,
      ImagePaths.mealRecipe(recipeId),
    );
    if (path == null) return null;
    return session.storage.retrieveFile(
      storageId: ImageService.storageId,
      path: path,
    );
  }

  // --- Helpers --------------------------------------------------------------

  bool _isAdmin(Session session) {
    final scopes = session.authenticated?.scopes ?? const <Scope>{};
    return scopes.contains(Scope.admin);
  }

  void _requireAdmin(Session session) {
    if (!_isAdmin(session)) {
      throw const ForbiddenException('Chỉ quản trị viên mới có quyền này.');
    }
  }

  Future<AppUser> _currentAppUser(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw const ForbiddenException('Cần đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authUserId);
  }
}
