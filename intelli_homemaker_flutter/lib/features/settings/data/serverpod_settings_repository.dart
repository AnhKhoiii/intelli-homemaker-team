import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import '../../../client.dart' as app_client;
import '../domain/family_member.dart';
import '../domain/family_member_draft.dart';
import '../domain/profile.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';
import '../domain/recipe_ingredient.dart';
import 'meal_recipe_repository.dart';
import 'settings_repository.dart';

/// Repository cài đặt và thông tin cá nhân kết nối Serverpod Endpoint ([UserProfileEndpoint], [FamilyGroupEndpoint]).
class ServerpodSettingsRepository implements SettingsRepository {
  ServerpodSettingsRepository({
    this.client,
    this.mealRecipeRepository,
    this.activeFamilyGroupIdProvider,
  });

  final Client? client;
  final MealRecipeRepository? mealRecipeRepository;
  final UuidValue? Function()? activeFamilyGroupIdProvider;

  Client get _client => client ?? app_client.client;

  @override
  Future<Profile> getProfile() async {
    try {
      final userProfile = await _client.userProfile.get();
      final name = userProfile.fullName?.trim().isNotEmpty == true
          ? userProfile.fullName!.trim()
          : (userProfile.userName?.trim().isNotEmpty == true
                ? userProfile.userName!.trim()
                : (userProfile.email?.split('@').first ?? 'Người dùng'));

      final words = name.split(' ').where((w) => w.isNotEmpty).toList();
      final avatarText = words.length >= 2
          ? '${words.first[0]}${words.last[0]}'.toUpperCase()
          : (name.isNotEmpty
                ? name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase()
                : 'ND');

      return Profile(
        name: name,
        avatarText: avatarText,
        familyRole: 'Thành viên',
        systemRole: 'Thành viên',
      );
    } catch (_) {
      return const Profile(
        name: 'Người dùng',
        avatarText: 'ND',
        familyRole: 'Thành viên',
        systemRole: 'Thành viên',
      );
    }
  }

  @override
  Future<List<FamilyMember>> getFamilyMembers() async {
    final groupId = activeFamilyGroupIdProvider?.call();
    if (groupId == null) return const [];

    try {
      final members = await _client.familyGroup.listMembers(groupId);
      return members.map((m) {
        final id = m.appUserId.toString();
        final resolvedName = (m.displayName?.trim().isNotEmpty ?? false)
            ? m.displayName!.trim()
            : ((m.userName?.trim().isNotEmpty ?? false)
                  ? m.userName!.trim()
                  : 'Thành viên #$id');
        return FamilyMember(
          id: id,
          name: resolvedName,
          avatarText: _initials(resolvedName),
          familyRole: 'Thành viên',
          systemRole: 'Thành viên',
          isCurrentUser: false,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft) async {
    final groupId = activeFamilyGroupIdProvider?.call();
    if (groupId == null) throw StateError('Chưa chọn nhóm gia đình.');

    final member = await _client.familyGroup.addMemberByEmail(
      groupId,
      draft.username,
    );
    return FamilyMember(
      id: member.appUserId.toString(),
      name: draft.username,
      avatarText: draft.username.isNotEmpty
          ? draft.username[0].toUpperCase()
          : 'TV',
      familyRole: draft.familyRole,
      systemRole: draft.systemRole,
      isCurrentUser: false,
    );
  }

  @override
  Future<FamilyMember> updateFamilyMember(FamilyMember member) async {
    return member;
  }

  @override
  Future<void> removeFamilyMember(String memberId) async {
    final groupId = activeFamilyGroupIdProvider?.call();
    if (groupId == null) throw StateError('Chưa chọn nhóm gia đình.');

    final appUserId = int.tryParse(memberId);
    if (appUserId != null) {
      await _client.familyGroup.removeMember(groupId, appUserId);
    }
  }

  @override
  Future<List<Recipe>> getRecipes() async {
    if (mealRecipeRepository != null) {
      return mealRecipeRepository!.listRecipes();
    }
    final recipes = await _client.mealRecipe.list();
    return recipes
        .map(
          (r) => Recipe(
            id: r.id.toString(),
            name: 'Công thức #${r.id?.uuid.substring(0, 6) ?? ""}',
            mealType: 'Món chính',
            ingredients: r.ingredients
                .map(
                  (i) => RecipeIngredient(
                    foodItemId: i.foodItem?.id?.uuid,
                    name: i.foodItem?.name ?? 'Nguyên liệu',
                    quantity: i.quantity,
                    measuringUnitId: i.measuringUnit?.id?.uuid,
                    unitName: i.measuringUnit?.name,
                  ).displayLabel,
                )
                .toList(),
            structuredIngredients: r.ingredients
                .map(
                  (i) => RecipeIngredient(
                    foodItemId: i.foodItem?.id?.uuid,
                    name: i.foodItem?.name ?? 'Nguyên liệu',
                    quantity: i.quantity,
                    measuringUnitId: i.measuringUnit?.id?.uuid,
                    unitName: i.measuringUnit?.name,
                  ),
                )
                .toList(),
            instructions: r.step.map((s) => s.description ?? '').toList(),
            prepTimeMinutes: 30,
            servings: 4,
          ),
        )
        .toList();
  }

  @override
  Future<Recipe> getRecipe(String recipeId) async {
    final r = await _client.mealRecipe.getById(UuidValue.fromString(recipeId));
    return Recipe(
      id: r.id.toString(),
      name: 'Công thức #${r.id?.uuid.substring(0, 6) ?? ""}',
      mealType: 'Món chính',
      ingredients: r.ingredients
          .map(
            (i) => RecipeIngredient(
              foodItemId: i.foodItem?.id?.uuid,
              name: i.foodItem?.name ?? 'Nguyên liệu',
              quantity: i.quantity,
              measuringUnitId: i.measuringUnit?.id?.uuid,
              unitName: i.measuringUnit?.name,
            ).displayLabel,
          )
          .toList(),
      structuredIngredients: r.ingredients
          .map(
            (i) => RecipeIngredient(
              foodItemId: i.foodItem?.id?.uuid,
              name: i.foodItem?.name ?? 'Nguyên liệu',
              quantity: i.quantity,
              measuringUnitId: i.measuringUnit?.id?.uuid,
              unitName: i.measuringUnit?.name,
            ),
          )
          .toList(),
      instructions: r.step.map((s) => s.description ?? '').toList(),
      prepTimeMinutes: 30,
      servings: 4,
    );
  }

  @override
  Future<Recipe> addRecipe(RecipeDraft draft) async {
    throw UnsupportedError('Tạo công thức cần cập nhật metadata.');
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    throw UnsupportedError('Cập nhật công thức chưa được hỗ trợ.');
  }

  @override
  Future<void> removeRecipe(String recipeId) async {
    throw UnsupportedError('Xóa công thức chưa được hỗ trợ.');
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'TV';
    if (parts.length == 1) {
      final single = parts.first;
      return (single.length >= 2 ? single.substring(0, 2) : single)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
