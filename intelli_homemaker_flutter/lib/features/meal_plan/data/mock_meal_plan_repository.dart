import '../domain/meal_dish.dart';
import '../domain/meal_type.dart';
import '../domain/planned_meal.dart';
import 'meal_plan_repository.dart';

class MockMealPlanRepository implements MealPlanRepository {
  MockMealPlanRepository({
    List<MealDish>? dishes,
    List<PlannedMeal>? initialPlans,
  }) {
    _dishes = dishes ?? _defaultDishes();
    _plans = List<PlannedMeal>.from(initialPlans ?? _defaultPlans());
  }

  late final List<MealDish> _dishes;
  late final List<PlannedMeal> _plans;

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  static List<MealDish> _defaultDishes() {
    return const [
      MealDish(
        id: 'dish_pancakes',
        name: 'Bánh pancake yến mạch',
        suggestedMealType: MealType.breakfast,
        preparationMinutes: 15,
        imageAssetPath: 'assets/images/meal_plan/pancakes.jpg',
      ),
      MealDish(
        id: 'dish_power_bowl',
        name: 'Power Bowl ức gà & quinoa',
        suggestedMealType: MealType.lunch,
        preparationMinutes: 20,
        imageAssetPath: 'assets/images/meal_plan/power_bowl.jpg',
      ),
      MealDish(
        id: 'dish_pasta',
        name: 'Mì Ý sốt cà chua bò bằm',
        suggestedMealType: MealType.dinner,
        preparationMinutes: 25,
        imageAssetPath: 'assets/images/meal_plan/pasta.jpg',
      ),
      MealDish(
        id: 'dish_pho_bo',
        name: 'Phở bò Hà Nội',
        suggestedMealType: MealType.breakfast,
        preparationMinutes: 30,
      ),
      MealDish(
        id: 'dish_salmon_salad',
        name: 'Salad cá hồi sốt mè rang',
        suggestedMealType: MealType.lunch,
        preparationMinutes: 15,
      ),
      MealDish(
        id: 'dish_chicken_soup',
        name: 'Súp gà nấm ngô ngọt',
        suggestedMealType: MealType.dinner,
        preparationMinutes: 20,
      ),
      MealDish(
        id: 'dish_avocado_toast',
        name: 'Bánh mì nướng bơ & trứng ốp',
        suggestedMealType: MealType.breakfast,
        preparationMinutes: 10,
      ),
      MealDish(
        id: 'dish_grilled_fish',
        name: 'Cá hồi áp chảo măng tây',
        suggestedMealType: MealType.dinner,
        preparationMinutes: 25,
      ),
    ];
  }

  static List<PlannedMeal> _defaultPlans() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));

    return [
      // Multiple meals for today
      PlannedMeal(
        date: today,
        mealType: MealType.breakfast,
        dishId: 'dish_pancakes',
      ),
      PlannedMeal(
        date: today,
        mealType: MealType.lunch,
        dishId: 'dish_power_bowl',
      ),
      PlannedMeal(
        date: today,
        mealType: MealType.dinner,
        dishId: 'dish_pasta',
      ),
      // Single meal for yesterday
      PlannedMeal(
        date: yesterday,
        mealType: MealType.breakfast,
        dishId: 'dish_pho_bo',
      ),
      // Single meal for tomorrow
      PlannedMeal(
        date: tomorrow,
        mealType: MealType.lunch,
        dishId: 'dish_salmon_salad',
      ),
      // Day after tomorrow has dinner
      PlannedMeal(
        date: dayAfter,
        mealType: MealType.dinner,
        dishId: 'dish_chicken_soup',
      ),
      // Note: day - 2 or day + 3 is naturally empty
    ];
  }

  @override
  Future<List<MealDish>> getAvailableDishes() async {
    return List.unmodifiable(_dishes);
  }

  @override
  Future<List<PlannedMeal>> getPlanForDate(DateTime date) async {
    final target = _normalize(date);
    return List.unmodifiable(
      _plans.where((p) => _normalize(p.date) == target).toList(),
    );
  }

  @override
  Future<bool> addDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    final target = _normalize(date);
    final exists = _plans.any(
      (p) =>
          _normalize(p.date) == target &&
          p.mealType == mealType &&
          p.dishId == dishId,
    );
    if (exists) return false;
    _plans.add(PlannedMeal(date: target, mealType: mealType, dishId: dishId));
    return true;
  }

  @override
  Future<void> removeDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    final target = _normalize(date);
    _plans.removeWhere(
      (p) =>
          _normalize(p.date) == target &&
          p.mealType == mealType &&
          p.dishId == dishId,
    );
  }

  /// Helper for test fixtures and state inspection
  List<PlannedMeal> get allPlans => List.unmodifiable(_plans);
}
