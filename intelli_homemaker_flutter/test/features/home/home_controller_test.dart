import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/application/home_controller.dart';
import 'package:intelli_homemaker_flutter/features/home/data/home_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/domain/home_summary.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';

class FailingHomeRepository implements HomeRepository {
  bool shouldFail = false;
  final MockHomeRepository delegate;

  FailingHomeRepository(this.delegate);

  @override
  Future<HomeSummary> loadSummary(DateTime date) async {
    if (shouldFail) throw Exception('Load summary error');
    return delegate.loadSummary(date);
  }
}

void main() {
  group('HomeController and HomeRepository', () {
    late MockTaskRepository taskRepo;
    late MockFridgeRepository fridgeRepo;
    late MockMealPlanRepository mealPlanRepo;
    late MockSettingsRepository settingsRepo;
    late MockHomeRepository homeRepo;
    late HomeController controller;

    setUp(() {
      taskRepo = MockTaskRepository();
      fridgeRepo = MockFridgeRepository();
      mealPlanRepo = MockMealPlanRepository();
      settingsRepo = MockSettingsRepository();

      homeRepo = MockHomeRepository(
        taskRepository: taskRepo,
        fridgeRepository: fridgeRepo,
        mealPlanRepository: mealPlanRepo,
        settingsRepository: settingsRepo,
      );
      controller = HomeController(repository: homeRepo);
    });

    tearDown(() {
      controller.dispose();
    });

    test('initial state and successful loadSummary', () async {
      expect(controller.isLoading, isFalse);
      expect(controller.summary, isNull);

      final future = controller.load();
      expect(controller.isLoading, isTrue);
      await future;

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.summary, isNotNull);

      final summary = controller.summary!;
      expect(summary.userName, isNotEmpty);
      expect(summary.openTaskCount, greaterThanOrEqualTo(0));
      expect(summary.expiringFoodCount, greaterThanOrEqualTo(0));
      expect(summary.mealsTodayCount, greaterThanOrEqualTo(0));
    });

    test('failing load sets error message and allows retry', () async {
      final failingRepo = FailingHomeRepository(homeRepo)..shouldFail = true;
      final errorController = HomeController(repository: failingRepo);

      await errorController.load();
      expect(errorController.errorMessage, isNotNull);
      expect(errorController.summary, isNull);

      failingRepo.shouldFail = false;
      await errorController.retry();
      expect(errorController.errorMessage, isNull);
      expect(errorController.summary, isNotNull);

      errorController.dispose();
    });
  });
}
