import 'dart:typed_data';

import 'recipe_ingredient.dart';

class RecipeDraft {
  const RecipeDraft({
    required this.name,
    this.description,
    required this.mealType,
    this.imageAsset,
    this.imageBytes,
    this.removeImage = false,
    this.prepTimeMinutes,
    this.servings,
    this.lastUsed,
    this.shareWithFamily = false,
    this.isPublic = false,
    this.ingredients = const [],
    this.structuredIngredients = const [],
    this.instructions = const [],
  });

  final String name;
  final String? description;
  final String mealType;
  final String? imageAsset;
  final Uint8List? imageBytes;
  final bool removeImage;
  final int? prepTimeMinutes;
  final int? servings;
  final String? lastUsed;
  final bool shareWithFamily;
  final bool isPublic;
  final List<String> ingredients;
  final List<RecipeIngredient> structuredIngredients;
  final List<String> instructions;

  void validate() {
    if (name.trim().isEmpty) {
      throw ArgumentError('Recipe name must not be empty');
    }
  }

  RecipeDraft normalized() {
    validate();
    final cleanedStructured = structuredIngredients
        .where((i) => i.name.trim().isNotEmpty)
        .map(
          (i) => RecipeIngredient(
            foodItemId: i.foodItemId,
            name: i.name.trim(),
            quantity: i.quantity > 0 ? i.quantity : 1.0,
            measuringUnitId: i.measuringUnitId,
            unitName: (i.unitName?.trim().isEmpty ?? true)
                ? null
                : i.unitName!.trim(),
          ),
        )
        .toList();
    final cleanedLabels = cleanedStructured.isNotEmpty
        ? cleanedStructured.map((i) => i.displayLabel).toList()
        : ingredients.map((i) => i.trim()).where((i) => i.isNotEmpty).toList();

    final cleanDescription = description?.trim();
    return RecipeDraft(
      name: name.trim(),
      description: (cleanDescription == null || cleanDescription.isEmpty)
          ? null
          : cleanDescription,
      mealType: mealType.trim().isEmpty ? 'Dinner' : mealType.trim(),
      imageAsset: imageAsset,
      imageBytes: imageBytes,
      removeImage: removeImage,
      prepTimeMinutes: prepTimeMinutes,
      servings: servings,
      lastUsed: lastUsed,
      shareWithFamily: shareWithFamily,
      isPublic: isPublic,
      ingredients: cleanedLabels,
      structuredIngredients: cleanedStructured,
      instructions: instructions
          .map((i) => i.trim())
          .where((i) => i.isNotEmpty)
          .toList(),
    );
  }
}
