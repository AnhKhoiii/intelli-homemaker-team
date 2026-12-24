import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/data/serverpod_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/planned_meal.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';

class _RecordingMealPlan extends MockMealPlanRepository {
  DateTime? asked;

  @override
  Future<List<PlannedMeal>> getPlanForDate(DateTime date) {
    asked = date;
    return super.getPlanForDate(date);
  }
}

void main() {
  test('asks the meal plan for the same calendar day in local time', () async {
    final mealPlan = _RecordingMealPlan();
    final repository = ServerpodHomeRepository(
      taskRepository: MockTaskRepository(),
      fridgeRepository: MockFridgeRepository(),
      mealPlanRepository: mealPlan,
      settingsRepository: MockSettingsRepository(),
    );

    await repository.loadSummary(DateTime.utc(2026, 12, 7));

    expect(mealPlan.asked, DateTime(2026, 12, 7));
  });
}
