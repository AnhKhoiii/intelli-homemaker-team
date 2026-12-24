import 'package:flutter/material.dart';

import '../features/assistant/presentation/widgets/meal_suggestion_card.dart';
import '../features/settings/application/recipes_controller.dart';
import '../features/settings/presentation/recipe_detail_screen.dart';

/// Mở công thức của một thẻ món. Server kiểm tra quyền xem lại lúc tải.
Future<void> openSuggestedRecipe(
  BuildContext context,
  RecipesController recipesController,
  String recipeId,
) async {
  // Bỏ công thức đang chọn trước đó để màn chi tiết không hiện nhầm nó.
  recipesController.clearSelectedRecipe();
  if (recipesController.isUsingServerpod) {
    await recipesController.selectRecipe(recipeId);
  }
  if (!context.mounted) return;
  final recipe = recipesController.selectedRecipe;
  if (recipe == null || recipe.id != recipeId) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(recipeUnavailableMessage)),
    );
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => RecipeDetailScreen(
        recipe: recipe,
        recipesController: recipesController,
      ),
    ),
  );
  recipesController.clearSelectedRecipe();
}
