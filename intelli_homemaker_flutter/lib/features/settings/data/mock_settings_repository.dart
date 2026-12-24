import '../domain/family_member.dart';
import '../domain/family_member_draft.dart';
import '../domain/profile.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';
import 'settings_repository.dart';

class MockSettingsRepository implements SettingsRepository {
  MockSettingsRepository({
    Profile? profile,
    List<FamilyMember>? initialMembers,
    List<Recipe>? initialRecipes,
  }) {
    _profile =
        profile ??
        const Profile(
          name: 'Minh Châu',
          avatarText: 'MC',
          familyRole: 'Mẹ',
          systemRole: 'Admin',
        );

    _members =
        initialMembers ??
        [
          const FamilyMember(
            id: 'member_1',
            name: 'Minh Châu',
            avatarText: 'MC',
            familyRole: 'Mẹ',
            systemRole: 'Admin',
            isCurrentUser: true,
          ),
          const FamilyMember(
            id: 'member_2',
            name: 'Lan Chi',
            avatarText: 'LC',
            familyRole: 'Con gái',
            systemRole: 'Thành viên',
            isCurrentUser: false,
          ),
          const FamilyMember(
            id: 'member_3',
            name: 'Hoàng Nam',
            avatarText: 'HN',
            familyRole: 'Con trai',
            systemRole: 'Thành viên',
            isCurrentUser: false,
          ),
        ];

    _recipes =
        initialRecipes ??
        [
          const Recipe(
            id: 'recipe_1',
            name: 'Lemon Risotto',
            mealType: 'Bữa tối',
            prepTimeMinutes: 25,
            lastUsed: '3 ngày trước',
            authorName: 'Minh Châu',
            ingredients: [
              'Gạo arborio',
              'Chanh vàng',
              'Phô mai parmesan',
              'Nước dùng rau củ',
            ],
            instructions: [
              'Đảo đều gạo với một chút dầu ô liu trên lửa vừa',
              'Thêm nước dùng ấm từng muỗng và khuấy đều tay',
              'Tắt bếp, trộn đều nước cốt chanh tươi và phô mai parmesan bào mịn',
            ],
          ),
          const Recipe(
            id: 'recipe_2',
            name: 'Berry Yogurt Bowl',
            mealType: 'Bữa sáng',
            prepTimeMinutes: 5,
            lastUsed: 'Hôm qua',
            authorName: 'Lan Chi',
            ingredients: [
              'Sữa chua Hy Lạp',
              'Việt quất & dâu tây',
              'Mật ong nguyên chất',
              'Ngũ cốc granola',
            ],
            instructions: [
              'Múc sữa chua Hy Lạp mát lạnh ra bát tô',
              'Xếp việt quất và dâu tây tươi cắt lát lên bề mặt',
              'Rưới mật ong và rắc một lớp granola giòn rụm',
            ],
          ),
          const Recipe(
            id: 'recipe_3',
            name: 'Bánh mì nướng bơ trứng',
            mealType: 'Bữa sáng',
            prepTimeMinutes: 10,
            lastUsed: '5 ngày trước',
            authorName: 'Hoàng Nam',
            ingredients: [
              'Bánh mì sandwich',
              'Quả bơ chín',
              'Trứng gà',
              'Muối hồng & tiêu đen',
            ],
            instructions: [
              'Nướng hai lát bánh mì vàng thơm hai mặt',
              'Nghiền nhuyễn bơ với chút muối tiêu rồi phết đều lên bánh',
              'Đặt trứng ốp la lòng đào lên trên và thưởng thức',
            ],
          ),
        ];
  }

  late Profile _profile;
  late final List<FamilyMember> _members;
  late final List<Recipe> _recipes;
  int _memberCounter = 100;
  int _recipeCounter = 100;

  @override
  Future<Profile> getProfile() async => _profile;

  @override
  Future<List<FamilyMember>> getFamilyMembers() async =>
      List.unmodifiable(_members);

  @override
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft) async {
    final normalized = draft.normalized();
    final initials = normalized.username.trim().isNotEmpty
        ? (normalized.username.trim().length >= 2
              ? normalized.username.trim().substring(0, 2).toUpperCase()
              : normalized.username.trim().toUpperCase())
        : 'MB';

    final member = FamilyMember(
      id: 'member_${_memberCounter++}',
      name: normalized.username,
      avatarText: initials,
      familyRole: normalized.familyRole,
      systemRole: normalized.systemRole,
      isCurrentUser: false,
    );
    _members.add(member);
    return member;
  }

  @override
  Future<FamilyMember> updateFamilyMember(FamilyMember member) async {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index == -1) {
      throw StateError('Family member with id ${member.id} not found');
    }
    _members[index] = member;
    return member;
  }

  @override
  Future<void> removeFamilyMember(String memberId) async {
    final index = _members.indexWhere((m) => m.id == memberId);
    if (index == -1) {
      throw StateError('Family member with id $memberId not found');
    }
    if (_members[index].isCurrentUser) {
      throw StateError('Cannot remove current user');
    }
    _members.removeAt(index);
  }

  @override
  Future<List<Recipe>> getRecipes() async => List.unmodifiable(_recipes);

  @override
  Future<Recipe> getRecipe(String recipeId) async {
    final index = _recipes.indexWhere((r) => r.id == recipeId);
    if (index == -1) {
      throw StateError('Recipe with id $recipeId not found');
    }
    return _recipes[index];
  }

  @override
  Future<Recipe> addRecipe(RecipeDraft draft) async {
    final normalized = draft.normalized();
    final recipe = Recipe(
      id: 'recipe_${_recipeCounter++}',
      name: normalized.name,
      mealType: normalized.mealType,
      imageAsset: normalized.imageAsset,
      prepTimeMinutes: normalized.prepTimeMinutes,
      servings: normalized.servings,
      lastUsed: normalized.lastUsed ?? 'Vừa tạo',
      ingredients: normalized.ingredients,
      instructions: normalized.instructions,
    );
    _recipes.add(recipe);
    return recipe;
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    final index = _recipes.indexWhere((r) => r.id == recipe.id);
    if (index == -1) {
      throw StateError('Recipe with id ${recipe.id} not found');
    }
    _recipes[index] = recipe;
    return recipe;
  }

  @override
  Future<void> removeRecipe(String recipeId) async {
    final index = _recipes.indexWhere((r) => r.id == recipeId);
    if (index == -1) {
      throw StateError('Recipe with id $recipeId not found');
    }
    _recipes.removeAt(index);
  }
}
