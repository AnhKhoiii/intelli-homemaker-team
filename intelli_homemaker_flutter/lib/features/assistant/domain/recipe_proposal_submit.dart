import '../../recipes/domain/recipe_ingredient.dart';

/// Dữ liệu người dùng xác nhận từ [RecipeProposalSheet].
class RecipeProposalSubmit {
  const RecipeProposalSubmit({
    required this.name,
    this.description,
    required this.shareWithFamily,
    required this.isPublic,
    this.mealType,
    this.prepTimeMinutes,
    this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String name;
  final String? description;
  final bool shareWithFamily;
  final bool isPublic;
  final String? mealType;
  final int? prepTimeMinutes;
  final int? servings;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
}
