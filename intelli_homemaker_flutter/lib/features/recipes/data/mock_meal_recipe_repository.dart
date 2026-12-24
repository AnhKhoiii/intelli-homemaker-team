import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';
import 'meal_recipe_repository.dart';

class MockMealRecipeRepository implements MealRecipeRepository {
  MockMealRecipeRepository({
    List<Recipe>? initialRecipes,
    this.simulateLatency = true,
  }) : _recipes = List<Recipe>.from(initialRecipes ?? _defaultRecipes);

  static const List<Recipe> _defaultRecipes = [
    Recipe(
      id: '018dc3f0-0000-7000-8000-000000000201',
      name: 'Canh chua cá lóc',
      mealType: 'Bữa tối',
      prepTimeMinutes: 30,
      servings: 4,
      authorName: 'Minh Châu',
      ingredients: ['Cá lóc', 'Cà chua', 'Dứa', 'Đậu bắp'],
      instructions: ['Sơ chế cá', 'Nấu nước dùng', 'Nêm nếm gia vị'],
    ),
    Recipe(
      id: '018dc3f0-0000-7000-8000-000000000202',
      name: 'Thịt kho tàu',
      mealType: 'Bữa tối',
      prepTimeMinutes: 45,
      servings: 4,
      authorName: 'Lan Chi',
      ingredients: ['Thịt ba chỉ', 'Trứng gà', 'Nước dừa'],
      instructions: ['Ướp thịt', 'Thắng nước màu', 'Kho liu riu'],
    ),
  ];

  final List<Recipe> _recipes;

  /// Giả lập độ trễ mạng. Test widget tắt đi vì timer không chạy khi chưa pump.
  final bool simulateLatency;

  Future<void> _wait(int milliseconds) => simulateLatency
      ? Future<void>.delayed(Duration(milliseconds: milliseconds))
      : Future<void>.value();

  @override
  bool get requiresCatalogSelection => false;
  int _nextId = 300;

  @override
  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async {
    await _wait(30);
    final skipped = _recipes.skip(offset ?? 0);
    return List.unmodifiable(skipped.take(limit ?? 50));
  }

  @override
  Future<Recipe?> getRecipe(String id) async {
    await _wait(20);
    final match = _recipes.where((r) => r.id == id);
    return match.isNotEmpty ? match.first : null;
  }

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    await _wait(50);
    final normalized = draft.normalized();
    final recipe = Recipe(
      id: '018dc3f0-0000-7000-8000-${(_nextId++).toString().padLeft(12, '0')}',
      name: normalized.name,
      description: normalized.description,
      mealType: normalized.mealType,
      prepTimeMinutes: normalized.prepTimeMinutes,
      servings: normalized.servings,
      imageAsset: normalized.imageAsset,
      authorName: 'Bạn',
      familyGroupId: normalized.shareWithFamily ? 'mock_family' : null,
      isPublic: normalized.isPublic,
      ingredients: normalized.ingredients,
      structuredIngredients: normalized.structuredIngredients,
      instructions: normalized.instructions,
    );
    _recipes.insert(0, recipe);
    return recipe;
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    await _wait(50);
    final index = _recipes.indexWhere((r) => r.id == recipe.id);
    if (index == -1) throw Exception('Công thức không tồn tại.');
    _recipes[index] = recipe;
    return recipe;
  }

  @override
  Future<void> deleteRecipe(String id) async {
    await _wait(50);
    _recipes.removeWhere((r) => r.id == id);
  }

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) =>
      listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) => listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset}) =>
      listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  }) async {
    final all = await listRecipes(limit: limit, offset: offset);
    if (search != null && search.isNotEmpty) {
      return all
          .where((r) => r.name.toLowerCase().contains(search.toLowerCase()))
          .toList();
    }
    return all;
  }

  @override
  Future<bool> bookmarkRecipe(String id) async => true;

  @override
  Future<bool> unbookmarkRecipe(String id) async => true;
}
