import 'dart:async';

import '../features/assistant/application/assistant_recipe_actions.dart';
import '../features/assistant/domain/recipe_proposal_submit.dart';
import '../features/recipes/application/recipes_controller.dart';
import '../features/recipes/data/meal_recipe_repository.dart';
import '../features/recipes/domain/meal_type_label.dart';
import '../features/recipes/domain/recipe.dart';
import '../features/recipes/domain/recipe_draft.dart';

/// Luật ghi công thức khi người dùng xác nhận một đề xuất của trợ lý.
class AssistantRecipeGateway implements AssistantRecipeActions {
  AssistantRecipeGateway({
    required this.recipes,
    required this.repository,
    required this.isActive,
    required this.onChanged,
  });

  final RecipesController recipes;
  final MealRecipeRepository repository;

  /// `AppShell` còn sống. Không tải lại màn chính sau khi nó đã đóng.
  final bool Function() isActive;

  /// Tải lại màn chính sau khi đã ghi và tải lại danh sách công thức.
  final void Function() onChanged;

  @override
  Future<void> create(RecipeDraft draft) async {
    await recipes.addRecipe(draft);
    await _refresh();
  }

  @override
  Future<void> update(String recipeId, RecipeProposalSubmit changes) async {
    final existing = await _find(recipeId);
    if (existing == null) {
      throw StateError('Không tìm thấy công thức.');
    }
    final updated = existing.copyWith(
      name: changes.name,
      description: changes.description,
      mealType: mealTypeLabelOrNull(changes.mealType) ?? existing.mealType,
      prepTimeMinutes: changes.prepTimeMinutes ?? existing.prepTimeMinutes,
      servings: changes.servings ?? existing.servings,
      structuredIngredients: changes.ingredients.isNotEmpty
          ? changes.ingredients
          : existing.structuredIngredients,
      ingredients: changes.ingredients.isNotEmpty
          ? changes.ingredients.map((i) => i.displayLabel).toList()
          : existing.ingredients,
      instructions: changes.steps.isNotEmpty
          ? changes.steps
          : existing.instructions,
    );
    await recipes.updateRecipe(updated);
    await _refresh();
  }

  @override
  Future<void> delete(String recipeId) async {
    await recipes.removeRecipe(recipeId);
    await _refresh();
  }

  /// Tìm trong danh sách đang có, rồi hỏi repository.
  Future<Recipe?> _find(String recipeId) async {
    for (final recipe in recipes.recipes) {
      if (recipe.id == recipeId) return recipe;
    }
    return repository.getRecipe(recipeId);
  }

  Future<void> _refresh() async {
    if (isActive()) await recipes.load();
    if (isActive()) onChanged();
  }
}
