import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';

abstract interface class MealRecipeRepository {
  /// Form công thức bắt buộc chọn nguyên liệu từ danh mục khi nguồn là server.
  bool get requiresCatalogSelection;

  Future<List<Recipe>> listRecipes({int? limit, int? offset});
  Future<Recipe?> getRecipe(String id);
  Future<Recipe> createRecipe(RecipeDraft draft);
  Future<Recipe> updateRecipe(Recipe recipe);
  Future<void> deleteRecipe(String id);

  Future<List<Recipe>> listMineRecipes({int? limit, int? offset});
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  });
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset});
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  });
  Future<bool> bookmarkRecipe(String id);
  Future<bool> unbookmarkRecipe(String id);
}
