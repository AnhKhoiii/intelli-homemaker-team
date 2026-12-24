import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_shell.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/assistant_launcher.dart';
import 'package:intelli_homemaker_flutter/features/family/data/mock_family_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/presentation/tasks_screen.dart';

void main() {
  late MockFridgeRepository fridgeRepo;
  late MockMealPlanRepository mealPlanRepo;
  late MockTaskRepository taskRepo;
  late MockSettingsRepository settingsRepo;
  late MockHomeRepository homeRepo;

  setUp(() {
    fridgeRepo = MockFridgeRepository();
    mealPlanRepo = MockMealPlanRepository();
    taskRepo = MockTaskRepository();
    settingsRepo = MockSettingsRepository();
    homeRepo = MockHomeRepository(
      taskRepository: taskRepo,
      fridgeRepository: fridgeRepo,
      mealPlanRepository: mealPlanRepo,
      settingsRepository: settingsRepo,
    );
  });

  group('AppShell 4-tab navigation and state retention', () {
    Widget createShell({int initialIndex = 0}) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: AppShell(
          fridgeRepository: fridgeRepo,
          mealPlanRepository: mealPlanRepo,
          taskRepository: taskRepo,
          settingsRepository: settingsRepo,
          homeRepository: homeRepo,
          initialIndex: initialIndex,
        ),
      );
    }

    testWidgets(
      'renders 4 tabs in navigation bar with Personal as initial tab',
      (tester) async {
        await tester.pumpWidget(createShell(initialIndex: 0));
        await tester.pumpAndSettle();

        // 4 destinations in navigation bar
        expect(find.text('Cá nhân'), findsWidgets);
        expect(find.text('Gia đình'), findsWidgets);
        expect(find.text('Chia sẻ'), findsOneWidget);
        expect(find.text('Cài đặt'), findsOneWidget);

        // Initial tab is Cá nhân (PersonalScreen)
        expect(find.text('Không gian cá nhân'), findsOneWidget);
        expect(find.text('Cần dùng sớm'), findsOneWidget);
        expect(find.text('Bữa ăn hôm nay'), findsOneWidget);

        // Switch to Gia đình (index 1)
        await tester.tap(find.text('Gia đình').first);
        await tester.pumpAndSettle();
        expect(find.text('Không gian gia đình'), findsWidgets);

        // Switch to Chia sẻ (index 2)
        await tester.tap(find.text('Chia sẻ'));
        await tester.pumpAndSettle();
        expect(find.text('Chia sẻ & công thức'), findsOneWidget);

        // Switch to Cài đặt (index 3)
        await tester.tap(find.text('Cài đặt'));
        await tester.pumpAndSettle();
        expect(find.text('Tài khoản'), findsOneWidget);
        expect(find.text('Đổi thông tin tên & avatar ›'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates from Personal screen actions to Tasks',
      (tester) async {
        await tester.pumpWidget(createShell(initialIndex: 0));
        await tester.pumpAndSettle();

        // Currently on Personal screen
        expect(find.text('Không gian cá nhân'), findsOneWidget);
        expect(find.text('Công việc'), findsWidgets);

        // Tap Công việc -> navigates to TasksScreen
        await tester.tap(find.text('Công việc').first);
        await tester.pumpAndSettle();
        expect(find.byType(TasksScreen), findsOneWidget);

        // Return to PersonalScreen
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Không gian cá nhân'), findsOneWidget);
      },
    );

    testWidgets(
      'preserves active tab across navigation and reloads',
      (tester) async {
        await tester.pumpWidget(createShell(initialIndex: 1));
        await tester.pumpAndSettle();

        // Verify initial index starts at Gia đình
        expect(find.text('Không gian gia đình'), findsWidgets);

        // Switch to Cài đặt
        await tester.tap(find.text('Cài đặt'));
        await tester.pumpAndSettle();
        expect(find.text('Đổi thông tin tên & avatar ›'), findsOneWidget);

        // Switch back to Gia đình
        await tester.tap(find.text('Gia đình'));
        await tester.pumpAndSettle();
        expect(find.text('Không gian gia đình'), findsWidgets);
      },
    );
  });

  group('AppShell assistant launcher lifecycle', () {
    Widget buildApp({
      required ValueNotifier<VoidCallback?> assistantAction,
      Key? shellKey,
      int initialIndex = 0,
    }) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => AssistantLauncher(
          action: assistantAction,
          child: child ?? const SizedBox.shrink(),
        ),
        home: AppShell(
          key: shellKey,
          fridgeRepository: fridgeRepo,
          mealPlanRepository: mealPlanRepo,
          taskRepository: taskRepo,
          settingsRepository: settingsRepo,
          homeRepository: homeRepo,
          assistantAction: assistantAction,
          initialIndex: initialIndex,
        ),
      );
    }

    testWidgets('launcher button is visible only on Gia đình tab', (
      tester,
    ) async {
      final action = ValueNotifier<VoidCallback?>(null);
      addTearDown(action.dispose);

      await tester.pumpWidget(buildApp(assistantAction: action));
      await tester.pumpAndSettle();

      final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
      // Tab Cá nhân (mặc định): ẩn nút chat.
      expect(buttonFinder, findsNothing);

      // Chuyển sang tab Gia đình: hiện nút chat.
      await tester.tap(find.text('Gia đình').first);
      await tester.pumpAndSettle();
      expect(buttonFinder, findsOneWidget);

      // Chuyển sang tab Chia sẻ: ẩn nút chat.
      await tester.tap(find.text('Chia sẻ'));
      await tester.pumpAndSettle();
      expect(buttonFinder, findsNothing);

      // Chuyển sang tab Cài đặt: ẩn nút chat.
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      expect(buttonFinder, findsNothing);

      // Quay lại tab Gia đình: hiện nút chat trở lại.
      await tester.tap(find.text('Gia đình').first);
      await tester.pumpAndSettle();
      expect(buttonFinder, findsOneWidget);
    });

    testWidgets(
      'replacing AppShell with a new key keeps the launcher button visible on Family tab',
      (tester) async {
        final action = ValueNotifier<VoidCallback?>(null);
        addTearDown(action.dispose);

        await tester.pumpWidget(
          buildApp(
            assistantAction: action,
            shellKey: const ValueKey('shell-1'),
            initialIndex: 1,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Mở trợ lý bếp'), findsOneWidget);

        await tester.pumpWidget(
          buildApp(
            assistantAction: action,
            shellKey: const ValueKey('shell-2'),
            initialIndex: 1,
          ),
        );
        await tester.pump();

        expect(find.bySemanticsLabel('Mở trợ lý bếp'), findsOneWidget);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('unmounting the whole app throws no exception', (tester) async {
      final action = ValueNotifier<VoidCallback?>(null);
      addTearDown(action.dispose);

      await tester.pumpWidget(
        buildApp(assistantAction: action, initialIndex: 1),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Mở trợ lý bếp'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(action.value, isNull);
    });

    testWidgets(
      'opening the chat hides the launcher button and popping shows it again',
      (tester) async {
        final action = ValueNotifier<VoidCallback?>(null);
        addTearDown(action.dispose);

        await tester.pumpWidget(
          buildApp(assistantAction: action, initialIndex: 1),
        );
        await tester.pumpAndSettle();

        final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
        expect(buttonFinder, findsOneWidget);

        await tester.tap(buttonFinder);
        await tester.pumpAndSettle();
        expect(buttonFinder, findsNothing);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(buttonFinder, findsOneWidget);
      },
    );

    testWidgets('disposing AppShell clears the active family id', (
      tester,
    ) async {
      final familyRepo = MockFamilyRepository();
      final reportedFamilyIds = <String?>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AppShell(
            fridgeRepository: fridgeRepo,
            mealPlanRepository: mealPlanRepo,
            taskRepository: taskRepo,
            settingsRepository: settingsRepo,
            familyRepository: familyRepo,
            homeRepository: homeRepo,
            onActiveFamilyChanged: reportedFamilyIds.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(reportedFamilyIds, isNotEmpty);
      expect(reportedFamilyIds.last, isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(reportedFamilyIds.last, isNull);
    });
  });
}
