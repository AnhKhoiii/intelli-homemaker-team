import 'package:flutter/material.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'app/app_shell.dart';
import 'app/app_theme.dart';
import 'client.dart';
import 'features/assistant/data/mock_assistant_repository.dart';
import 'features/assistant/data/serverpod_assistant_repository.dart';
import 'features/assistant/presentation/widgets/assistant_launcher.dart';
import 'screens/sign_in_screen.dart';
import 'features/family/data/mock_family_repository.dart';
import 'features/family/data/serverpod_family_repository.dart';
import 'features/fridge/data/mock_food_catalog_repository.dart';
import 'features/fridge/data/mock_fridge_repository.dart';
import 'features/fridge/data/serverpod_food_catalog_repository.dart';
import 'features/fridge/data/serverpod_fridge_repository.dart';
import 'features/home/data/mock_home_repository.dart';
import 'features/home/data/serverpod_home_repository.dart';
import 'features/meal_plan/data/mock_meal_plan_repository.dart';
import 'features/meal_plan/data/serverpod_meal_plan_repository.dart';
import 'features/settings/data/mock_meal_recipe_repository.dart';
import 'features/settings/data/mock_settings_repository.dart';
import 'features/settings/data/serverpod_meal_recipe_repository.dart';
import 'features/settings/data/serverpod_settings_repository.dart';
import 'features/tasks/data/mock_task_repository.dart';
import 'features/tasks/data/serverpod_task_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
  } catch (e, st) {
    debugPrint('Serverpod client initialization failed: $e\n$st');
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // App-lifetime notifier; intentionally not disposed so AppShell.dispose()'s
  // post-frame callback never writes to a disposed ValueNotifier on unmount.
  final ValueNotifier<VoidCallback?> _assistantAction =
      ValueNotifier<VoidCallback?>(null);
  String? _activeFamilyId;
  Widget? _signedInApp;
  bool? _builtForClientReady;

  UuidValue? _activeFamilyGroupIdProvider() {
    final id = _activeFamilyId;
    if (id == null) return null;
    try {
      return UuidValue.fromString(id);
    } catch (e) {
      debugPrint('Invalid active family ID "$id": $e');
      return null;
    }
  }

  Widget _buildSignedInApp(BuildContext context) {
    final ready = isClientReady;
    if (_signedInApp != null && _builtForClientReady == ready) {
      return _signedInApp!;
    }

    final familyRepo = ready
        ? ServerpodFamilyRepository()
        : MockFamilyRepository();

    final fridgeRepo = ready
        ? ServerpodFridgeRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockFridgeRepository();

    final taskRepo = ready
        ? ServerpodTaskRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockTaskRepository();

    final mealPlanRepo = ready
        ? ServerpodMealPlanRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockMealPlanRepository();

    final catalogRepo = ready
        ? ServerpodFoodCatalogRepository()
        : MockFoodCatalogRepository();

    final mealRecipeRepo = ready
        ? ServerpodMealRecipeRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockMealRecipeRepository();

    final settingsRepo = ready
        ? ServerpodSettingsRepository(
            mealRecipeRepository: mealRecipeRepo,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockSettingsRepository();

    final homeRepo = ready
        ? ServerpodHomeRepository(
            taskRepository: taskRepo,
            fridgeRepository: fridgeRepo,
            mealPlanRepository: mealPlanRepo,
            settingsRepository: settingsRepo,
          )
        : MockHomeRepository(
            taskRepository: taskRepo,
            fridgeRepository: fridgeRepo,
            mealPlanRepository: mealPlanRepo,
            settingsRepository: settingsRepo,
          );

    final assistantRepo = ready
        ? ServerpodAssistantRepository(
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockAssistantRepository();

    _builtForClientReady = ready;
    return _signedInApp = AppShell(
      fridgeRepository: fridgeRepo,
      mealPlanRepository: mealPlanRepo,
      taskRepository: taskRepo,
      settingsRepository: settingsRepo,
      familyRepository: familyRepo,
      foodCatalogRepository: catalogRepo,
      mealRecipeRepository: mealRecipeRepo,
      homeRepository: homeRepo,
      assistantRepository: assistantRepo,
      assistantAction: _assistantAction,
      onActiveFamilyChanged: (id) {
        _activeFamilyId = id;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Intelli Homemaker',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => AssistantLauncher(
        action: _assistantAction,
        child: child ?? const SizedBox.shrink(),
      ),
      home: SignInScreen(signedInBuilder: _buildSignedInApp),
    );
  }
}
