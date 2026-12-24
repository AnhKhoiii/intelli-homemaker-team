import 'package:intelli_homemaker_server/src/access/admin_access.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Kiểm quyền trên một công thức, dùng chung cho API công thức và API ảnh.
///
/// Các hàm nhận mã người gọi từ `FamilyAccess.requireCaller`. Công thức không
/// tồn tại thì ném [NotFoundException].
class MealRecipeAccess {
  MealRecipeAccess({
    MealRecipeService? recipes,
    FamilyGroupService? familyGroups,
    AdminAccess? admin,
  }) : _recipes = recipes ?? MealRecipeService(),
       _familyGroups = familyGroups ?? FamilyGroupService(),
       _admin = admin ?? const AdminAccess();

  final MealRecipeService _recipes;
  final FamilyGroupService _familyGroups;
  final AdminAccess _admin;

  /// Trả công thức nếu người gọi được xem: công khai, tự tạo, thuộc gia đình
  /// của họ, hoặc họ là admin. Không thì ném [ForbiddenException] với
  /// [deniedMessage].
  ///
  /// `MealRecipeSuggestionService` lọc cùng luật này bằng SQL (trừ admin). Đổi
  /// luật thì phải đổi cả hai nơi.
  Future<MealRecipe> requireReadable(
    Session session,
    UuidValue recipeId,
    int appUserId, {
    required String deniedMessage,
  }) async {
    final recipe = await _requireRecipe(session, recipeId);
    if (_admin.isAdmin(session) ||
        recipe.isPublic ||
        recipe.creatorId == appUserId) {
      return recipe;
    }
    final familyGroupId = recipe.familyGroupId;
    if (familyGroupId != null &&
        await _familyGroups.isMember(session, familyGroupId, appUserId)) {
      return recipe;
    }
    throw ForbiddenException(deniedMessage);
  }

  /// Trả công thức nếu người gọi là người tạo hoặc admin. Không thì ném
  /// [ForbiddenException] với [deniedMessage].
  Future<MealRecipe> requireOwner(
    Session session,
    UuidValue recipeId,
    int appUserId, {
    required String deniedMessage,
  }) async {
    final recipe = await _requireRecipe(session, recipeId);
    if (!_admin.isAdmin(session) && recipe.creatorId != appUserId) {
      throw ForbiddenException(deniedMessage);
    }
    return recipe;
  }

  Future<MealRecipe> _requireRecipe(Session session, UuidValue recipeId) async {
    final recipe = await _recipes.getById(session, recipeId);
    if (recipe == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }
    return recipe;
  }
}
