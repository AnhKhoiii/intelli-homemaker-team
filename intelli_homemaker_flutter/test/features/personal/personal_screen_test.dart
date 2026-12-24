import 'package:intelli_homemaker_flutter/features/settings/data/account_repository.dart';
import 'package:intelli_homemaker_flutter/shared/data/image_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/application/home_controller.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/application/meal_plan_controller.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/personal/presentation/personal_screen.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/pages/edit_profile_screen.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/widgets/profile_card.dart';
import 'package:intelli_homemaker_flutter/features/tasks/application/tasks_controller.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';

class _PersonalHost extends StatefulWidget {
  const _PersonalHost({required this.signedIn});

  final ValueNotifier<bool> signedIn;

  @override
  State<_PersonalHost> createState() => _PersonalHostState();
}

class _PersonalHostState extends State<_PersonalHost> {
  late final FridgeController _fridgeController;
  late final MealPlanController _mealPlanController;
  late final TasksController _tasksController;
  late final SettingsController _settingsController;
  late final HomeController _homeController;

  @override
  void initState() {
    super.initState();
    final fridgeRepo = MockFridgeRepository();
    final mealPlanRepo = MockMealPlanRepository();
    final taskRepo = MockTaskRepository();
    final settingsRepo = MockSettingsRepository();
    final homeRepo = MockHomeRepository(
      taskRepository: taskRepo,
      fridgeRepository: fridgeRepo,
      mealPlanRepository: mealPlanRepo,
      settingsRepository: settingsRepo,
    );

    _fridgeController = FridgeController(repository: fridgeRepo)..load();
    _mealPlanController = MealPlanController(repository: mealPlanRepo)..load();
    _tasksController = TasksController(repository: taskRepo)..load();
    _settingsController = SettingsController(repository: settingsRepo)..load();
    _homeController = HomeController(repository: homeRepo)..load();
  }

  @override
  void dispose() {
    _fridgeController.dispose();
    _mealPlanController.dispose();
    _tasksController.dispose();
    _settingsController.dispose();
    _homeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PersonalScreen(
        homeController: _homeController,
        fridgeController: _fridgeController,
        mealPlanController: _mealPlanController,
        settingsController: _settingsController,
        tasksController: _tasksController,
        accountRepository: MockAccountRepository(),
        imageRepository: const OfflineImageRepository(),
      ),
    );
  }
}

void main() {
  testWidgets(
    'popping EditProfileScreen after PersonalScreen unmounts does not reload disposed controllers',
    (tester) async {
      final signedIn = ValueNotifier<bool>(true);
      addTearDown(signedIn.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ValueListenableBuilder<bool>(
            valueListenable: signedIn,
            builder: (context, isSignedIn, _) => isSignedIn
                ? _PersonalHost(signedIn: signedIn)
                : const Scaffold(body: Text('Signed out')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProfileCard), findsOneWidget);

      await tester.tap(find.byType(ProfileCard));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);

      // Simulate sign-out unmounting PersonalScreen and disposing its controllers
      // while EditProfileScreen is still on top of the navigator stack.
      signedIn.value = false;
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Signed out'), findsOneWidget);
    },
  );
}
