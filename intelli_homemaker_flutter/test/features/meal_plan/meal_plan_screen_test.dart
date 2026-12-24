import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/application/meal_plan_controller.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_dish.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/presentation/meal_plan_screen.dart';

void main() {
  group('MealPlanScreen', () {
    late MockMealPlanRepository repository;
    late MealPlanController controller;

    setUp(() async {
      repository = MockMealPlanRepository();
      controller = MealPlanController(repository: repository);
      await controller.load();
    });

    testWidgets('renders title, calendar strip and 3 meal sections', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MealPlanScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kế hoạch ăn uống'), findsOneWidget);
      expect(find.text('Bữa sáng'), findsOneWidget);
      expect(find.text('Bữa trưa'), findsOneWidget);
      expect(find.text('Bữa tối'), findsOneWidget);

      // Default plans include pancakes for breakfast, power bowl for lunch, pasta for dinner
      expect(find.text('Bánh pancake yến mạch'), findsOneWidget);
      expect(find.text('Power Bowl ức gà & quinoa'), findsOneWidget);
      expect(find.text('Mì Ý sốt cà chua bò bằm'), findsOneWidget);
    });

    testWidgets('selecting another date updates displayed meals', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MealPlanScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Today has pancake
      expect(find.text('Bánh pancake yến mạch'), findsOneWidget);

      // Select tomorrow (tomorrow has Salad cá hồi in default mock fixture)
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await controller.selectDate(tomorrow);
      await tester.pumpAndSettle();

      expect(find.text('Salad cá hồi sốt mè rang'), findsOneWidget);
      expect(find.text('Bánh pancake yến mạch'), findsNothing);
    });

    testWidgets('adding a dish via add form adds it to the meal section', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MealPlanScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Thêm món' for breakfast (which currently has pancake)
      final addButtons = find.text('Thêm món');
      await tester.tap(addButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Chọn món · Bữa sáng'), findsOneWidget);

      // Add 'Bánh mì nướng bơ & trứng ốp'
      final avocadoToast = find.text('Bánh mì nướng bơ & trứng ốp');
      expect(avocadoToast, findsOneWidget);
      await tester.tap(avocadoToast);
      await tester.pumpAndSettle();

      // Bottom sheet closed and dish is in breakfast
      expect(find.text('Bánh mì nướng bơ & trứng ốp'), findsOneWidget);
    });

    testWidgets(
      'removing a dish shows confirmation dialog and removes on confirm',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: MealPlanScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bánh pancake yến mạch'), findsOneWidget);

        // Tap remove button on pancake card
        final removeButtons = find.byTooltip('Xóa món');
        await tester.tap(removeButtons.first);
        await tester.pumpAndSettle();

        // Confirmation dialog
        expect(find.text('Xóa món khỏi kế hoạch'), findsOneWidget);
        expect(find.text('Xóa'), findsOneWidget);

        // Confirm
        await tester.tap(find.text('Xóa'));
        await tester.pumpAndSettle();

        // Pancake is removed
        expect(find.text('Bánh pancake yến mạch'), findsNothing);
      },
    );

    testWidgets('shows error state with retry button when load fails', (
      tester,
    ) async {
      final errorRepo = _FailingMealPlanRepository();
      final errorController = MealPlanController(repository: errorRepo);
      await errorController.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MealPlanScreen(controller: errorController),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Không thể tải dữ liệu kế hoạch bữa ăn. Vui lòng thử lại.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);

      errorRepo.shouldFail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('Bữa sáng'), findsOneWidget);
    });
  });
}

class _FailingMealPlanRepository extends MockMealPlanRepository {
  bool shouldFail = true;

  @override
  Future<List<MealDish>> getAvailableDishes() async {
    if (shouldFail) throw Exception('Network error');
    return super.getAvailableDishes();
  }
}
