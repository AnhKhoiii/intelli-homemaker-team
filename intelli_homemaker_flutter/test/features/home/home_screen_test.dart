import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/application/home_controller.dart';
import 'package:intelli_homemaker_flutter/features/home/data/home_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/domain/home_summary.dart';
import 'package:intelli_homemaker_flutter/features/home/presentation/home_screen.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';

class FailingHomeRepository implements HomeRepository {
  bool shouldFail = false;
  final MockHomeRepository delegate;

  FailingHomeRepository(this.delegate);

  @override
  Future<HomeSummary> loadSummary(DateTime date) async {
    if (shouldFail) throw Exception('Load failed');
    return delegate.loadSummary(date);
  }
}

Widget createHomeScreen({
  required HomeController controller,
  VoidCallback? onOpenTasks,
  VoidCallback? onOpenFridge,
  VoidCallback? onOpenPlan,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: HomeScreen(
        controller: controller,
        onOpenTasks: onOpenTasks ?? () {},
        onOpenFridge: onOpenFridge ?? () {},
        onOpenPlan: onOpenPlan ?? () {},
      ),
    ),
  );
}

void main() {
  testWidgets('home sections have recognizable category icons', (tester) async {
    final controller = HomeController(repository: MockHomeRepository());
    addTearDown(controller.dispose);
    await controller.load();
    await tester.pumpWidget(createHomeScreen(controller: controller));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.checklist_rounded), findsOneWidget);
    expect(find.byIcon(Icons.kitchen_rounded), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_rounded), findsOneWidget);
  });
  group('HomeScreen Widget Tests', () {
    late MockHomeRepository repository;
    late HomeController controller;

    setUp(() {
      repository = MockHomeRepository(
        taskRepository: MockTaskRepository(),
        fridgeRepository: MockFridgeRepository(),
        mealPlanRepository: MockMealPlanRepository(),
        settingsRepository: MockSettingsRepository(),
      );
      controller = HomeController(repository: repository);
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('renders greeting and 3 dashboard sections', (
      tester,
    ) async {
      await controller.load();

      await tester.pumpWidget(createHomeScreen(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Xin chào, Minh Châu'), findsOneWidget);
      expect(find.text('Công việc'), findsOneWidget);
      expect(find.text('Cần dùng sớm'), findsOneWidget);
      expect(find.text('Bữa ăn hôm nay'), findsOneWidget);
    });

    testWidgets(
      'tapping section actions triggers navigation callbacks',
      (tester) async {
        await controller.load();

        var openedTasks = false;
        var openedFridge = false;
        var openedPlan = false;

        await tester.pumpWidget(
          createHomeScreen(
            controller: controller,
            onOpenTasks: () => openedTasks = true,
            onOpenFridge: () => openedFridge = true,
            onOpenPlan: () => openedPlan = true,
          ),
        );
        await tester.pumpAndSettle();

        // Tap 'Xem tất cả' on tasks section
        await tester.tap(find.text('Xem tất cả'));
        await tester.pumpAndSettle();
        expect(openedTasks, isTrue);

        // Tap 'Xem tủ lạnh' on expiring section
        await tester.tap(find.text('Xem tủ lạnh'));
        await tester.pumpAndSettle();
        expect(openedFridge, isTrue);

        // Tap 'Xem kế hoạch' on meals section
        await tester.ensureVisible(find.text('Xem kế hoạch'));
        await tester.tap(find.text('Xem kế hoạch'));
        await tester.pumpAndSettle();
        expect(openedPlan, isTrue);
      },
    );

    testWidgets('shows error state and allows retry on load error', (
      tester,
    ) async {
      final failingRepo = FailingHomeRepository(repository)..shouldFail = true;
      final errorController = HomeController(repository: failingRepo);
      await errorController.load();

      await tester.pumpWidget(createHomeScreen(controller: errorController));
      await tester.pumpAndSettle();

      expect(find.textContaining('Không thể tải tổng quan'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      failingRepo.shouldFail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('Xin chào, Minh Châu'), findsOneWidget);

      errorController.dispose();
    });
  });
}
