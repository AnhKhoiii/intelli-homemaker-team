import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API công thức nấu ăn.
class MealRecipeEndpoint extends Endpoint {
  static const int _maxIngredients = 100;
  static const int _maxSteps = 100;

  final MealRecipeService _recipes = MealRecipeService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();

  @override
  bool get requireLogin => true;

  /// Tạo công thức. `id` và `createdAt` trong [recipe] bị bỏ qua.
  Future<MealRecipe> create(Session session, MealRecipe recipe) async {
    _validateRecipe(recipe);
    final me = await _currentAppUser(session);
    if (recipe.familyGroupId != null) {
      await _requireMembership(session, recipe.familyGroupId!, me.id!);
    }
    return _recipes.create(session, recipe, creatorId: me.id);
  }

  /// Cập nhật công thức (chỉ người tạo hoặc Admin).
  Future<MealRecipe> update(Session session, MealRecipe recipe) async {
    if (recipe.id == null) {
      throw const ValidationException(
        'ID công thức không được để trống khi cập nhật.',
      );
    }
    _validateRecipe(recipe);
    final me = await _currentAppUser(session);
    if (recipe.familyGroupId != null && !_isAdmin(session)) {
      await _requireMembership(session, recipe.familyGroupId!, me.id!);
    }
    return _recipes.update(
      session,
      recipe,
      currentUserId: me.id,
      isAdmin: _isAdmin(session),
    );
  }

  /// Xóa công thức (chỉ người tạo hoặc Admin).
  Future<void> delete(Session session, UuidValue id) async {
    final me = await _currentAppUser(session);
    await _recipes.delete(
      session,
      id,
      currentUserId: me.id,
      isAdmin: _isAdmin(session),
    );
  }

  Future<MealRecipe> getById(Session session, UuidValue id) async {
    final me = await _currentAppUser(session);
    final recipe = await _recipes.getById(session, id);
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
      throw const ForbiddenException('Bạn không có quyền xem công thức này.');
    }
    return recipe;
  }

  /// Danh sách công thức do người gọi tạo.
  Future<List<MealRecipe>> listMine(
    Session session, {
    int? limit,
    int? offset,
  }) async {
    final me = await _currentAppUser(session);
    return _recipes.listMine(session, me.id!, limit: limit, offset: offset);
  }

  /// Danh sách công thức chia sẻ cho nhóm gia đình.
  Future<List<MealRecipe>> listFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final me = await _currentAppUser(session);
    await _requireMembership(session, familyGroupId, me.id!);
    return _recipes.listFamily(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Khám phá công thức công khai (toàn hệ thống).
  Future<List<MealRecipe>> listPublic(
    Session session, {
    String? search,
    int? limit,
    int? offset,
  }) {
    return _recipes.listPublic(
      session,
      search: search,
      limit: limit,
      offset: offset,
    );
  }

  /// Danh sách công thức người dùng đã lưu (bookmark).
  Future<List<MealRecipe>> listSaved(
    Session session, {
    int? limit,
    int? offset,
  }) async {
    final me = await _currentAppUser(session);
    return _recipes.listSaved(session, me.id!, limit: limit, offset: offset);
  }

  /// Lưu công thức (bookmark).
  Future<bool> saveBookmark(Session session, UuidValue recipeId) async {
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
      throw const ForbiddenException('Bạn không có quyền lưu công thức này.');
    }
    await _recipes.saveBookmark(session, me.id!, recipeId);
    return true;
  }

  /// Bỏ lưu công thức (unbookmark).
  Future<bool> removeBookmark(Session session, UuidValue recipeId) async {
    final me = await _currentAppUser(session);
    return _recipes.removeBookmark(session, me.id!, recipeId);
  }

  /// Danh sách công thức mà người gọi có quyền xem.
  Future<List<MealRecipe>> list(
    Session session, {
    int? limit,
    int? offset,
  }) async {
    final me = await _currentAppUser(session);
    if (_isAdmin(session)) {
      return _recipes.list(session, limit: limit, offset: offset);
    }
    final families = await _familyGroups.listForUser(session, me.id!);
    final familyIds = families.map((g) => g.id).whereType<UuidValue>().toSet();
    return _recipes.listVisibleForUser(
      session,
      appUserId: me.id!,
      familyGroupIds: familyIds,
      limit: limit,
      offset: offset,
    );
  }

  void _validateRecipe(MealRecipe recipe) {
    if (recipe.ingredients.length > _maxIngredients) {
      throw const ValidationException(
        'Công thức tối đa $_maxIngredients nguyên liệu.',
      );
    }
    if (recipe.step.length > _maxSteps) {
      throw const ValidationException('Công thức tối đa $_maxSteps bước.');
    }
  }

  Future<AppUser> _currentAppUser(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw const ForbiddenException('Cần đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authUserId);
  }

  bool _isAdmin(Session session) {
    final scopes = session.authenticated?.scopes ?? const <Scope>{};
    return scopes.contains(Scope.admin);
  }

  Future<void> _requireMembership(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    final isMember = await _familyGroups.isMember(
      session,
      familyGroupId,
      appUserId,
    );
    if (!isMember) {
      throw const ForbiddenException(
        'Bạn không phải là thành viên của nhóm gia đình này.',
      );
    }
  }
}
