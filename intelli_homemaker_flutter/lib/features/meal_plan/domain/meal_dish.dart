import 'package:flutter/foundation.dart';
import 'meal_type.dart';

@immutable
class MealDish {
  const MealDish({
    required this.id,
    required this.name,
    required this.suggestedMealType,
    required this.preparationMinutes,
    this.lastUsed,
    this.imageAssetPath,
  });

  final String id;
  final String name;
  final MealType suggestedMealType;
  final int preparationMinutes;
  final DateTime? lastUsed;
  final String? imageAssetPath;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealDish &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          suggestedMealType == other.suggestedMealType &&
          preparationMinutes == other.preparationMinutes &&
          lastUsed == other.lastUsed &&
          imageAssetPath == other.imageAssetPath;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      suggestedMealType.hashCode ^
      preparationMinutes.hashCode ^
      lastUsed.hashCode ^
      imageAssetPath.hashCode;
}
