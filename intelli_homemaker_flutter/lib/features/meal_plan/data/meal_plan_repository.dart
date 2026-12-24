import '../domain/meal_dish.dart';
import '../domain/meal_type.dart';
import '../domain/planned_meal.dart';

abstract interface class MealPlanRepository {
  Future<List<MealDish>> getAvailableDishes();
  Future<List<PlannedMeal>> getPlanForDate(DateTime date);
  Future<bool> addDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  });
  Future<void> removeDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  });
}
