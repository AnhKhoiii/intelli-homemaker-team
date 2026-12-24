import 'package:flutter/material.dart';
import 'assistant_recipe_gateway.dart';
import 'assistant_task_gateway.dart';
import 'open_suggested_recipe.dart';
import '../features/assistant/data/assistant_repositories.dart';
import '../features/assistant/data/mock_assistant_repository.dart';
import '../features/assistant/presentation/assistant_chat_screen.dart';
import '../client.dart' show AuthClient, OfflineAuthClient;
import '../features/auth/data/auth_repository.dart';
import '../features/family/data/family_repository.dart';
import '../features/fridge/data/food_catalog_repository.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/fridge/presentation/fridge_screen.dart';
import '../features/fridge/presentation/reminders_screen.dart';
import '../features/family/presentation/family_screen.dart';
import '../features/home/data/home_repository.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/personal/presentation/personal_screen.dart';
import '../features/recipes/data/meal_recipe_repository.dart';
import '../features/recipes/data/recipe_image_repository.dart';
import '../features/settings/data/account_repository.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/share/presentation/recipe_library_screen.dart';
import '../features/stats/data/mock_stats_repository.dart';
import '../features/stats/data/stats_repository.dart';
import '../features/tasks/data/task_repository.dart';
import '../shared/data/image_repository.dart';
import 'app_controllers.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.fridgeRepository,
    required this.mealPlanRepository,
    required this.taskRepository,
    required this.settingsRepository,
    this.familyRepository,
    this.foodCatalogRepository,
    this.mealRecipeRepository,
    this.recipeImageRepository,
    this.homeRepository,
    this.assistant,
    this.accountRepository,
    this.imageRepository,
    this.authRepository,
    this.authClient = const OfflineAuthClient(),
    this.statsRepository,
    this.assistantAction,
    this.onActiveFamilyChanged,
    this.initialIndex = 0,
  });

  final FridgeRepository fridgeRepository;
  final MealPlanRepository mealPlanRepository;
  final TaskRepository taskRepository;
  final SettingsRepository settingsRepository;
  final FamilyRepository? familyRepository;
  final FoodCatalogRepository? foodCatalogRepository;
  final MealRecipeRepository? mealRecipeRepository;
  final RecipeImageRepository? recipeImageRepository;
  final HomeRepository? homeRepository;
  final AssistantRepositories? assistant;
  final AccountRepository? accountRepository;
  final ImageRepository? imageRepository;
  final StatsRepository? statsRepository;
  final AuthRepository? authRepository;
  final AuthClient authClient;
  final ValueNotifier<VoidCallback?>? assistantAction;
  final void Function(String? familyId)? onActiveFamilyChanged;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _tabCount = 4;
  static const int _familyTabIndex = 1;

  late final AccountRepository _accountRepository;
  late final ImageRepository _imageRepository;
  late final StatsRepository _statsRepository;
  late final AppControllers _controllers;
  late final AssistantRepositories _assistant;
  late int _currentIndex;
  bool _isAssistantOpen = false;

  /// Màn chat đang mở, để đóng khi đổi gia đình.
  Route<void>? _assistantRoute;
  late final VoidCallback _openAssistantAction = _openAssistant;

  void _syncAssistantAction() {
    final action = widget.assistantAction;
    if (action == null) return;
    final shouldShow = !_isAssistantOpen && _currentIndex == _familyTabIndex;
    final target = shouldShow ? _openAssistantAction : null;
    if (action.value != target) {
      action.value = target;
    }
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex >= 0 && widget.initialIndex < _tabCount
        ? widget.initialIndex
        : 0;
    _assistant = widget.assistant ?? MockAssistantRepository().asRepositories;
    _accountRepository = widget.accountRepository ?? MockAccountRepository();
    _imageRepository = widget.imageRepository ?? const OfflineImageRepository();
    _statsRepository = widget.statsRepository ?? MockStatsRepository();
    _controllers = AppControllers(
      fridgeRepository: widget.fridgeRepository,
      mealPlanRepository: widget.mealPlanRepository,
      taskRepository: widget.taskRepository,
      settingsRepository: widget.settingsRepository,
      familyRepository: widget.familyRepository,
      foodCatalogRepository: widget.foodCatalogRepository,
      mealRecipeRepository: widget.mealRecipeRepository,
      recipeImageRepository: widget.recipeImageRepository,
      homeRepository: widget.homeRepository,
      onActiveFamilyChanged: widget.onActiveFamilyChanged,
      onFamilyChanged: _closeAssistant,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncAssistantAction();
      }
    });
  }

  @override
  void dispose() {
    final action = widget.assistantAction;
    if (action != null) {
      final installed = _openAssistantAction;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (action.value == installed) {
          action.value = null;
        }
      });
    }
    _controllers.dispose();
    super.dispose();
  }

  void _onSelectTab(int index) {
    if (index >= 0 && index < _tabCount) {
      setState(() {
        _currentIndex = index;
      });
      _syncAssistantAction();
      if (index == 0) {
        _controllers.home.load();
      }
    }
  }

  /// Trợ lý chỉ làm việc trong gia đình lúc mở, nên đổi gia đình thì đóng
  /// màn chat (cả khi nó không nằm trên cùng).
  void _closeAssistant() {
    final route = _assistantRoute;
    _assistantRoute = null;
    if (route == null || !route.isActive) return;
    route.navigator?.removeRoute(route);
  }

  Future<void> _openAssistant() async {
    _isAssistantOpen = true;
    _syncAssistantAction();
    final familyName = _controllers.family.selectedSpace?.name;
    final taskGateway = AssistantTaskGateway(
      tasks: _controllers.tasks,
      repository: widget.taskRepository,
      isActive: () => mounted,
      onChanged: _controllers.home.load,
    );
    final recipeGateway = AssistantRecipeGateway(
      recipes: _controllers.recipes,
      repository: _controllers.mealRecipeRepository,
      isActive: () => mounted,
      onChanged: _controllers.home.load,
    );
    try {
      await Navigator.of(context).push<void>(
        _assistantRoute = MaterialPageRoute<void>(
          builder: (routeContext) => AssistantChatScreen(
            consents: _assistant.consents,
            chat: _assistant.chat,
            conversations: _assistant.conversations,
            fridge: _assistant.fridge,
            mealPlans: _assistant.mealPlans,
            activeFamilyId: _assistant.activeFamilyId,
            tasks: taskGateway,
            recipes: recipeGateway,
            familyName: familyName,
            onMealPlanChanged: () {
              if (!mounted) return;
              _controllers.mealPlan.load();
              _controllers.home.load();
            },
            onOpenRecipe: (chatContext, recipeId) => openSuggestedRecipe(
              chatContext,
              _controllers.recipes,
              recipeId,
            ),
            onFridgeChanged: (familyId) {
              if (!mounted || familyId != _controllers.family.selectedSpaceId) {
                return;
              }
              _controllers.fridge.load();
              _controllers.home.load();
            },
            onOpenFridge: () {
              Navigator.of(routeContext).popUntil((route) => route.isFirst);
              _onSelectTab(_familyTabIndex);
              _openFridge();
            },
            onGoToFamily: () {
              Navigator.of(routeContext).popUntil((route) => route.isFirst);
              _onSelectTab(_familyTabIndex);
            },
          ),
        ),
      );
    } finally {
      _assistantRoute = null;
      _isAssistantOpen = false;
      if (mounted) {
        _syncAssistantAction();
      }
    }
  }

  /// Mở màn Tủ lạnh như từ tab Gia đình. Dùng context của shell vì màn gọi mở
  /// chat có thể đã bị đóng.
  void _openFridge() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => FridgeScreen(
          controller: _controllers.fridge,
          onOpenReminders: () => Navigator.of(routeContext).push<void>(
            MaterialPageRoute<void>(
              builder: (remindersContext) => RemindersScreen(
                controller: _controllers.fridge,
                onNavigateToFridge: () => Navigator.of(remindersContext).pop(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          PersonalScreen(
            homeController: _controllers.home,
            fridgeController: _controllers.fridge,
            mealPlanController: _controllers.mealPlan,
            settingsController: _controllers.settings,
            tasksController: _controllers.tasks,
            accountRepository: _accountRepository,
            imageRepository: _imageRepository,
          ),
          FamilyScreen(
            familySpacesController: _controllers.family,
            fridgeController: _controllers.fridge,
            mealPlanController: _controllers.mealPlan,
            tasksController: _controllers.tasks,
            settingsController: _controllers.settings,
            statsRepository: _statsRepository,
          ),
          RecipeLibraryScreen(recipesController: _controllers.recipes),
          SettingsScreen(
            accountRepository: _accountRepository,
            imageRepository: _imageRepository,
            authRepository:
                widget.authRepository ?? const OfflineAuthRepository(),
            authClient: widget.authClient,
            assistantSettings: widget.assistant?.settings,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Cá nhân',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Gia đình',
          ),
          NavigationDestination(
            icon: Icon(Icons.share_outlined),
            selectedIcon: Icon(Icons.share),
            label: 'Chia sẻ',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }
}
