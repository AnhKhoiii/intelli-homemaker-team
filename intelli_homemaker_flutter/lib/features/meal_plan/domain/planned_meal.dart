import 'package:flutter/foundation.dart';
import 'meal_type.dart';

@immutable
class PlannedMeal {
  PlannedMeal({
    required DateTime date,
    required this.mealType,
    required this.dishId,
  }) : date = DateTime(date.year, date.month, date.day);

  final DateTime date;
  final MealType mealType;
  final String dishId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlannedMeal &&
          runtimeType == other.runtimeType &&
          date.year == other.date.year &&
          date.month == other.date.month &&
          date.day == other.date.day &&
          mealType == other.mealType &&
          dishId == other.dishId;

  @override
  int get hashCode =>
      date.year.hashCode ^
      date.month.hashCode ^
      date.day.hashCode ^
      mealType.hashCode ^
      dishId.hashCode;
}
