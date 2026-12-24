import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_dish.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/presentation/widgets/meal_plan_add_form.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/presentation/widgets/meal_plan_calendar.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/presentation/widgets/meal_plan_dish_card.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/presentation/widgets/meal_plan_section.dart';

void main() {
  final testDish1 = const MealDish(
    id: 'dish_1',
    name: 'Bánh pancake yến mạch',
    suggestedMealType: MealType.breakfast,
    preparationMinutes: 15,
    imageAssetPath: 'assets/images/meal_plan/pancakes.jpg',
  );

  final testDish2 = const MealDish(
    id: 'dish_2',
    name: 'Power Bowl ức gà',
    suggestedMealType: MealType.lunch,
    preparationMinutes: 20,
    imageAssetPath: null,
  );

  group('MealPlanCalendar widget', () {
    testWidgets('renders calendar strip and triggers onDateSelected', (
      tester,
    ) async {
      final baseDate = DateTime(2026, 10, 10);
      DateTime? selected;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MealPlanCalendar(
              selectedDate: baseDate,
              datesWithPlans: {baseDate, DateTime(2026, 10, 11)},
              onDateSelected: (d) => selected = d,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Today day number should be rendered
      expect(find.text('10'), findsWidgets);

      // Tap on day 11
      await tester.tap(find.text('11').first);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.day, 11);
    });

    testWidgets(
      'updates visible dates when selectedDate changes in didUpdateWidget',
      (tester) async {
        final initialDate = DateTime(2026, 10, 10);
        final newDate = DateTime(2026, 11, 20);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: MealPlanCalendar(
                selectedDate: initialDate,
                onDateSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('10'), findsWidgets);
        expect(find.text('20'), findsNothing);

        // Re-pump with distant new date
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: MealPlanCalendar(
                selectedDate: newDate,
                onDateSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('20'), findsWidgets);
      },
    );
  });

  group('MealPlanDishCard widget', () {
    testWidgets('renders dish details and fires onRemove', (tester) async {
      bool removed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MealPlanDishCard(
              dish: testDish1,
              onRemove: () => removed = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bánh pancake yến mạch'), findsOneWidget);
      expect(find.text('15 phút'), findsOneWidget);

      // Find and tap remove button
      final removeBtn = find.byIcon(Icons.close);
      expect(removeBtn, findsOneWidget);
      await tester.tap(removeBtn);
      await tester.pumpAndSettle();

      expect(removed, isTrue);
    });

    testWidgets('renders fallback icon when imageAssetPath is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MealPlanDishCard(
              dish: testDish2,
              onRemove: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Power Bowl ức gà'), findsOneWidget);
      expect(find.byIcon(Icons.restaurant_rounded), findsOneWidget);
    });
  });

  group('MealPlanSection widget', () {
    testWidgets('renders empty state when no planned dishes and triggers add', (
      tester,
    ) async {
      bool addPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MealPlanSection(
              mealType: MealType.breakfast,
              dishes: const [],
              onAddPressed: () => addPressed = true,
              onRemoveDish: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bữa sáng'), findsOneWidget);
      expect(find.text('Chưa có món nào được lên kế hoạch'), findsOneWidget);

      await tester.tap(find.text('Chưa có món nào được lên kế hoạch'));
      await tester.pumpAndSettle();

      expect(addPressed, isTrue);
    });

    testWidgets('renders dishes list when planned dishes present', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MealPlanSection(
              mealType: MealType.breakfast,
              dishes: [testDish1],
              onAddPressed: () {},
              onRemoveDish: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bữa sáng'), findsOneWidget);
      expect(find.text('Bánh pancake yến mạch'), findsOneWidget);
      expect(find.text('Chưa có món nào được lên kế hoạch'), findsNothing);
    });
  });

  group('MealPlanAddForm widget', () {
    testWidgets('shows suggested and added badges and disables added dishes', (
      tester,
    ) async {
      MealDish? selected;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MealPlanAddForm(
              mealType: MealType.breakfast,
              availableDishes: [testDish1, testDish2],
              plannedDishIds: const {'dish_2'}, // dish_2 is already planned
              onDishSelected: (d) => selected = d,
              onClose: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chọn món · Bữa sáng'), findsOneWidget);
      // testDish1 matches breakfast -> Suggested ('Gợi ý')
      expect(find.text('Gợi ý'), findsOneWidget);
      // testDish2 is already planned -> Added ('Đã thêm')
      expect(find.text('Đã thêm'), findsOneWidget);

      // Tapping added dish does not trigger selection
      await tester.tap(find.text('Power Bowl ức gà'));
      await tester.pumpAndSettle();
      expect(selected, isNull);

      // Tapping suggested dish triggers selection
      await tester.tap(find.text('Bánh pancake yến mạch'));
      await tester.pumpAndSettle();
      expect(selected, isNotNull);
      expect(selected!.id, 'dish_1');
    });
  });
}
