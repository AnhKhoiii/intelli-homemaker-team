import 'recipe_ingredient.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    this.description,
    this.imageAsset,
    required this.mealType,
    this.prepTimeMinutes,
    this.servings,
    this.lastUsed,
    this.authorName,
    this.familyGroupId,
    this.isPublic = false,
    this.ingredients = const [],
    this.structuredIngredients = const [],
    this.instructions = const [],
  });

  final String id;
  final String name;
  final String? description;
  final String? imageAsset;
  final String mealType;
  final int? prepTimeMinutes;
  final int? servings;
  final String? lastUsed;
  final String? authorName;
  final String? familyGroupId;
  final bool isPublic;
  final List<String> ingredients;
  final List<RecipeIngredient> structuredIngredients;
  final List<String> instructions;

  Recipe copyWith({
    String? id,
    String? name,
    String? description,
    String? imageAsset,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    String? lastUsed,
    String? authorName,
    String? familyGroupId,
    bool clearFamilyGroupId = false,
    bool? isPublic,
    List<String>? ingredients,
    List<RecipeIngredient>? structuredIngredients,
    List<String>? instructions,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageAsset: imageAsset ?? this.imageAsset,
      mealType: mealType ?? this.mealType,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      servings: servings ?? this.servings,
      lastUsed: lastUsed ?? this.lastUsed,
      authorName: authorName ?? this.authorName,
      familyGroupId: clearFamilyGroupId
          ? null
          : (familyGroupId ?? this.familyGroupId),
      isPublic: isPublic ?? this.isPublic,
      ingredients: ingredients ?? this.ingredients,
      structuredIngredients:
          structuredIngredients ?? this.structuredIngredients,
      instructions: instructions ?? this.instructions,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Recipe && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
