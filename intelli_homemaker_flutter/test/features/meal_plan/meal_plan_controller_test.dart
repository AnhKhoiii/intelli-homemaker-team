import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/application/meal_plan_controller.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_dish.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/planned_meal.dart';

class FakeMealPlanRepository implements MealPlanRepository {
  FakeMealPlanRepository({
    List<MealDish>? dishes,
    List<PlannedMeal>? initialPlans,
    this.shouldThrow = false,
  }) : _dishes =
           dishes ??
           [
             const MealDish(
               id: 'dish_1',
               name: 'Bánh pancake yến mạch',
               suggestedMealType: MealType.breakfast,
               preparationMinutes: 15,
               imageAssetPath: 'assets/images/meal_plan/pancakes.jpg',
             ),
             const MealDish(
               id: 'dish_2',
               name: 'Salad gà áp chảo',
               suggestedMealType: MealType.lunch,
               preparationMinutes: 20,
               imageAssetPath: 'assets/images/meal_plan/power_bowl.jpg',
             ),
           ],
       _plans = List<PlannedMeal>.from(initialPlans ?? []);

  final List<MealDish> _dishes;
  final List<PlannedMeal> _plans;
  bool shouldThrow;

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Future<List<MealDish>> getAvailableDishes() async {
    if (shouldThrow) throw Exception('Simulated network error');
    return List.unmodifiable(_dishes);
  }

  @override
  Future<List<PlannedMeal>> getPlanForDate(DateTime date) async {
    if (shouldThrow) throw Exception('Simulated network error');
    final target = _normalizeDate(date);
    return _plans.where((p) => _normalizeDate(p.date) == target).toList();
  }

  @override
  Future<bool> addDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    if (shouldThrow) throw Exception('Simulated network error');
    final target = _normalizeDate(date);
    final exists = _plans.any(
      (p) =>
          _normalizeDate(p.date) == target &&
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
    if (shouldThrow) throw Exception('Simulated network error');
    final target = _normalizeDate(date);
    _plans.removeWhere(
      (p) =>
          _normalizeDate(p.date) == target &&
          p.mealType == mealType &&
          p.dishId == dishId,
    );
  }
}

void main() {
  group('MealPlanController', () {
    late FakeMealPlanRepository repository;
    final today = DateTime(2026, 10, 9);
    final tomorrow = DateTime(2026, 10, 10);

    setUp(() {
      repository = FakeMealPlanRepository(
        initialPlans: [
          PlannedMeal(
            date: today,
            mealType: MealType.breakfast,
            dishId: 'dish_1',
          ),
        ],
      );
    });

    test('load exposes dishes and selected day plan', () async {
      final controller = MealPlanController(
        repository: repository,
        initialDate: today,
      );
      await controller.load();

      expect(controller.availableDishes.map((d) => d.id), ['dish_1', 'dish_2']);
      expect(controller.selectedDayPlan.map((m) => m.dishId), ['dish_1']);
      expect(controller.datesWithPlans.contains(today), isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      controller.dispose();
    });

    test('selectDate switches date and loads plan for new date', () async {
      final controller = MealPlanController(
        repository: repository,
        initialDate: today,
      );
      await controller.load();

      expect(controller.selectedDayPlan.length, 1);

      await controller.selectDate(tomorrow);
      expect(controller.selectedDate, tomorrow);
      expect(controller.selectedDayPlan, isEmpty);

      controller.dispose();
    });

    test('addDish prevents duplicates in same meal slot', () async {
      final controller = MealPlanController(
        repository: repository,
        initialDate: today,
      );
      await controller.load();

      // dish_1 is already in today's breakfast
      final addedAgain = await controller.addDish(MealType.breakfast, 'dish_1');
      expect(addedAgain, isFalse);
      expect(controller.selectedDayPlan.length, 1);

      // adding dish_1 to lunch is permitted
      final addedLunch = await controller.addDish(MealType.lunch, 'dish_1');
      expect(addedLunch, isTrue);
      expect(controller.selectedDayPlan.length, 2);

      controller.dispose();
    });

    test(
      'removeDish removes meal from current date and updates plan',
      () async {
        final controller = MealPlanController(
          repository: repository,
          initialDate: today,
        );
        await controller.load();
        expect(controller.selectedDayPlan.length, 1);

        await controller.removeDish(MealType.breakfast, 'dish_1');
        expect(controller.selectedDayPlan, isEmpty);
        expect(controller.datesWithPlans.contains(today), isFalse);

        controller.dispose();
      },
    );

    test(
      'repository exception sets actionErrorMessage without wiping day plan',
      () async {
        final controller = MealPlanController(
          repository: repository,
          initialDate: today,
        );
        await controller.load();

        repository.shouldThrow = true;
        final added = await controller.addDish(MealType.dinner, 'dish_2');
        expect(added, isFalse);
        expect(controller.actionErrorMessage, isNotNull);
        expect(controller.errorMessage, isNull);
        // Selected plan is preserved on failure
        expect(controller.selectedDayPlan.length, 1);

        repository.shouldThrow = false;
        await controller.retry();
        expect(controller.errorMessage, isNull);
        expect(controller.selectedDayPlan.length, 1);

        controller.dispose();
      },
    );
  });
}
