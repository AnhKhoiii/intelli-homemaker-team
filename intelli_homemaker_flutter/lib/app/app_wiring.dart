import 'package:flutter/widgets.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../client.dart' as app_client;
import '../features/assistant/data/assistant_repositories.dart';
import '../features/assistant/data/mock_assistant_repository.dart';
import '../features/assistant/data/serverpod/serverpod_assistant_repositories.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/family/data/family_repository.dart';
import '../features/family/data/mock_family_repository.dart';
import '../features/family/data/serverpod_family_repository.dart';
import '../features/fridge/data/food_catalog_repository.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/fridge/data/mock_food_catalog_repository.dart';
import '../features/fridge/data/mock_fridge_repository.dart';
import '../features/fridge/data/serverpod_food_catalog_repository.dart';
import '../features/fridge/data/serverpod_fridge_repository.dart';
import '../features/home/data/home_repository.dart';
import '../features/home/data/mock_home_repository.dart';
import '../features/home/data/serverpod_home_repository.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/meal_plan/data/mock_meal_plan_repository.dart';
import '../features/meal_plan/data/serverpod_meal_plan_repository.dart';
import '../features/recipes/data/meal_recipe_repository.dart';
import '../features/recipes/data/mock_meal_recipe_repository.dart';
import '../features/recipes/data/recipe_image_repository.dart';
import '../features/recipes/data/serverpod_meal_recipe_repository.dart';
import '../features/settings/data/account_repository.dart';
import '../features/settings/data/mock_settings_repository.dart';
import '../features/settings/data/serverpod_settings_repository.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/stats/data/mock_stats_repository.dart';
import '../features/stats/data/serverpod_stats_repository.dart';
import '../features/stats/data/stats_repository.dart';
import '../features/tasks/data/mock_task_repository.dart';
import '../features/tasks/data/serverpod_task_repository.dart';
import '../features/tasks/data/task_repository.dart';
import '../shared/data/image_repository.dart';
import '../shared/utils/app_image_cache.dart';
import 'app_shell.dart';

/// Nơi duy nhất của app người dùng đọc `client` toàn cục. Chọn bản thật hoặc
/// bản Mock cho mọi repository, rồi dựng [AppShell].
class AppWiring {
  AppWiring({
    app_client.AuthClient? authClient,
    AuthRepository? authRepository,
    bool Function()? isClientReady,
    Client Function()? clientProvider,
  }) : authClient = authClient ?? app_client.defaultAuthClient,
       _isClientReady = isClientReady ?? (() => app_client.isClientReady),
       _clientProvider = clientProvider ?? (() => app_client.client) {
    this.authRepository =
        authRepository ??
        ServerpodAuthRepository(clientProvider: _clientProvider);
  }

  final app_client.AuthClient authClient;
  late final AuthRepository authRepository;
  final bool Function() _isClientReady;
  final Client Function() _clientProvider;

  /// App-lifetime notifier; intentionally not disposed so AppShell.dispose()'s
  /// post-frame callback never writes to a disposed ValueNotifier on unmount.
  final ValueNotifier<VoidCallback?> assistantAction =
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

  /// Dựng lại khi client đổi trạng thái sẵn sàng, còn không thì giữ bản cũ.
  Widget buildSignedInApp(BuildContext context) {
    final ready = _isClientReady();
    if (_signedInApp != null && _builtForClientReady == ready) {
      return _signedInApp!;
    }
    _builtForClientReady = ready;
    return _signedInApp = _build(ready ? _clientProvider() : null);
  }

  /// [client] là `null` thì dùng bản Mock.
  Widget _build(Client? client) {
    final FamilyRepository familyRepo = client != null
        ? ServerpodFamilyRepository(client: client)
        : MockFamilyRepository();
    final FridgeRepository fridgeRepo = client != null
        ? ServerpodFridgeRepository(
            client: client,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockFridgeRepository();
    final TaskRepository taskRepo = client != null
        ? ServerpodTaskRepository(
            client: client,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockTaskRepository();
    final MealPlanRepository mealPlanRepo = client != null
        ? ServerpodMealPlanRepository(
            client: client,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockMealPlanRepository();
    final FoodCatalogRepository catalogRepo = client != null
        ? ServerpodFoodCatalogRepository(client: client)
        : MockFoodCatalogRepository();
    final MealRecipeRepository mealRecipeRepo = client != null
        ? ServerpodMealRecipeRepository(
            client: client,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockMealRecipeRepository();
    final SettingsRepository settingsRepo = client != null
        ? ServerpodSettingsRepository(
            client: client,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockSettingsRepository();
    final HomeRepository homeRepo = client != null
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
    final StatsRepository statsRepo = client != null
        ? ServerpodStatsRepository(client: client)
        : MockStatsRepository();
    final AssistantRepositories assistant = client != null
        ? serverpodAssistantRepositories(
            client: client,
            activeFamilyGroupIdProvider: _activeFamilyGroupIdProvider,
          )
        : MockAssistantRepository().asRepositories;
    final AccountRepository accountRepo = client != null
        ? ServerpodAccountRepository(client: client)
        : MockAccountRepository();
    final RecipeImageRepository recipeImageRepo = client != null
        ? ServerpodRecipeImageRepository(client: client)
        : const OfflineRecipeImageRepository();
    final ImageRepository imageRepo = client != null
        ? ServerpodImageRepository(client: client)
        : const OfflineImageRepository();
    AppImageCache.install(
      AppImageCache(
        images: imageRepo,
        isSignedIn: () => authClient.isAuthenticated,
      ),
    );

    return AppShell(
      fridgeRepository: fridgeRepo,
      mealPlanRepository: mealPlanRepo,
      taskRepository: taskRepo,
      settingsRepository: settingsRepo,
      familyRepository: familyRepo,
      foodCatalogRepository: catalogRepo,
      mealRecipeRepository: mealRecipeRepo,
      recipeImageRepository: recipeImageRepo,
      homeRepository: homeRepo,
      assistant: assistant,
      accountRepository: accountRepo,
      imageRepository: imageRepo,
      statsRepository: statsRepo,
      authRepository: authRepository,
      authClient: authClient,
      assistantAction: assistantAction,
      onActiveFamilyChanged: (id) {
        _activeFamilyId = id;
      },
    );
  }
}
