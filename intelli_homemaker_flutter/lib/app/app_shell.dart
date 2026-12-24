import 'package:flutter/material.dart';
import 'open_suggested_recipe.dart';
import '../features/assistant/data/assistant_repository.dart';
import '../features/assistant/data/mock_assistant_repository.dart';
import '../features/assistant/presentation/assistant_chat_screen.dart';
import '../features/assistant/presentation/widgets/recipe_proposal_sheet.dart';
import '../features/fridge/application/fridge_controller.dart';
import '../features/fridge/data/food_catalog_repository.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/fridge/presentation/fridge_screen.dart';
import '../features/fridge/presentation/reminders_screen.dart';
import '../features/family/application/family_spaces_controller.dart';
import '../features/family/data/family_repository.dart';
import '../features/family/presentation/family_screen.dart';
import '../features/home/application/home_controller.dart';
import '../features/home/data/home_repository.dart';
import '../features/home/data/mock_home_repository.dart';
import '../features/meal_plan/application/meal_plan_controller.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/personal/presentation/personal_screen.dart';
import '../features/share/presentation/recipe_library_screen.dart';
import '../features/settings/application/recipes_controller.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/meal_recipe_repository.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/domain/recipe.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tasks/application/tasks_controller.dart';
import '../features/tasks/data/task_repository.dart';
import '../features/tasks/domain/task_item.dart';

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
    this.homeRepository,
    this.assistantRepository,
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
  final HomeRepository? homeRepository;
  final AssistantRepository? assistantRepository;
  final ValueNotifier<VoidCallback?>? assistantAction;
  final void Function(String? familyId)? onActiveFamilyChanged;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _tabCount = 4;
  static const int _familyTabIndex = 1;

  late final FridgeController _fridgeController;
  late final MealPlanController _mealPlanController;
  late final TasksController _tasksController;
  late final SettingsController _settingsController;
  late final RecipesController _recipesController;
  late final HomeController _homeController;
  late final FamilySpacesController _familySpacesController;
  late final AssistantRepository _assistantRepository;
  late int _currentIndex;
  String? _lastSpaceId;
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
    _assistantRepository =
        widget.assistantRepository ?? MockAssistantRepository();
    _familySpacesController = FamilySpacesController(
      repository: widget.familyRepository,
    );
    _familySpacesController.addListener(_onFamilySpaceChanged);
    _familySpacesController.load();

    _fridgeController = FridgeController(
      repository: widget.fridgeRepository,
      catalogRepository: widget.foodCatalogRepository,
    );
    _fridgeController.load();

    _mealPlanController = MealPlanController(
      repository: widget.mealPlanRepository,
    );
    _mealPlanController.load();

    _tasksController = TasksController(repository: widget.taskRepository);
    _tasksController.load();

    _settingsController = SettingsController(
      repository: widget.settingsRepository,
    );
    _settingsController.load();

    _recipesController = RecipesController(
      repository: widget.settingsRepository,
      mealRecipeRepository: widget.mealRecipeRepository,
      foodCatalogRepository: widget.foodCatalogRepository,
      activeFamilyIdProvider: widget.familyRepository != null
          ? () => _familySpacesController.selectedSpaceId
          : null,
    );
    _recipesController.load();

    _homeController = HomeController(
      repository:
          widget.homeRepository ??
          MockHomeRepository(
            taskRepository: widget.taskRepository,
            fridgeRepository: widget.fridgeRepository,
            mealPlanRepository: widget.mealPlanRepository,
            settingsRepository: widget.settingsRepository,
          ),
    );
    _homeController.load();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncAssistantAction();
      }
    });
  }

  void _onFamilySpaceChanged() {
    final currentId = _familySpacesController.selectedSpaceId;
    if (currentId != _lastSpaceId) {
      _lastSpaceId = currentId;
      widget.onActiveFamilyChanged?.call(currentId);
      _closeAssistant();
      _fridgeController.load();
      _mealPlanController.load();
      _tasksController.load();
      _recipesController.setFamilyId(currentId);
      _recipesController.load();
      _homeController.load();
    }
  }

  @override
  void dispose() {
    widget.onActiveFamilyChanged?.call(null);
    final action = widget.assistantAction;
    if (action != null) {
      final installed = _openAssistantAction;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (action.value == installed) {
          action.value = null;
        }
      });
    }
    _familySpacesController.removeListener(_onFamilySpaceChanged);
    _fridgeController.dispose();
    _mealPlanController.dispose();
    _tasksController.dispose();
    _settingsController.dispose();
    _recipesController.dispose();
    _homeController.dispose();
    _familySpacesController.dispose();
    super.dispose();
  }

  void _onSelectTab(int index) {
    if (index >= 0 && index < _tabCount) {
      setState(() {
        _currentIndex = index;
      });
      _syncAssistantAction();
      if (index == 0) {
        _homeController.load();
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
    final familyName = _familySpacesController.selectedSpace?.name;
    try {
      await Navigator.of(context).push<void>(
        _assistantRoute = MaterialPageRoute<void>(
          builder: (routeContext) => AssistantChatScreen(
            repository: _assistantRepository,
            familyName: familyName,
            onMealPlanChanged: () {
              if (!mounted) return;
              _mealPlanController.load();
              _homeController.load();
            },
            onOpenRecipe: (chatContext, recipeId) =>
                openSuggestedRecipe(chatContext, _recipesController, recipeId),
            onCreateTask: (draft) async {
              await _tasksController.addTask(draft);
              if (mounted) {
                await _tasksController.load();
                _homeController.load();
              }
            },
            onUpdateTask:
                ({
                  required taskId,
                  title,
                  description,
                  dueDate,
                  isCompleted,
                }) => _updateTaskFromAssistant(
                  taskId: taskId,
                  title: title,
                  description: description,
                  dueDate: dueDate,
                  isCompleted: isCompleted,
                ),
            onDeleteTask: (taskId) async {
              await _tasksController.deleteTask(taskId);
              if (mounted) {
                await _tasksController.load();
                _homeController.load();
              }
            },
            onCreateRecipe: (draft) async {
              await _recipesController.addRecipe(draft);
              if (mounted) {
                await _recipesController.load();
                _homeController.load();
              }
            },
            onUpdateRecipe: ({required recipeId, required draft}) =>
                _updateRecipeFromAssistant(recipeId: recipeId, draft: draft),
            onDeleteRecipe: (recipeId) async {
              await _recipesController.removeRecipe(recipeId);
              if (mounted) {
                await _recipesController.load();
                _homeController.load();
              }
            },
            onLoadAssignees: () async {
              if (_tasksController.assignees.isNotEmpty) {
                return _tasksController.assignees;
              }
              return widget.taskRepository.getAssignees();
            },
            onFridgeChanged: (familyId) {
              if (!mounted ||
                  familyId != _familySpacesController.selectedSpaceId) {
                return;
              }
              _fridgeController.load();
              _homeController.load();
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

  Future<void> _updateTaskFromAssistant({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) async {
    TaskItem? existing;
    for (final t in _tasksController.tasks) {
      if (t.id == taskId) {
        existing = t;
        break;
      }
    }
    if (existing == null) {
      final familyTasks = await widget.taskRepository.getTasks(
        TaskScope.family,
      );
      for (final t in familyTasks) {
        if (t.id == taskId) {
          existing = t;
          break;
        }
      }
    }
    if (existing == null) {
      final personalTasks = await widget.taskRepository.getTasks(
        TaskScope.personal,
      );
      for (final t in personalTasks) {
        if (t.id == taskId) {
          existing = t;
          break;
        }
      }
    }
    if (existing == null) {
      throw StateError('Không tìm thấy công việc.');
    }
    final updated = existing.copyWith(
      title: title ?? existing.title,
      description: description ?? existing.description,
      dueDate: dueDate ?? existing.dueDate,
      isDone: isCompleted ?? existing.isDone,
    );
    await _tasksController.updateTask(
      updated,
      updateDescription: description != null,
    );
    if (mounted) {
      await _tasksController.load();
      _homeController.load();
    }
  }

  static String? _localizeRecipeMealType(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'breakfast':
      case 'bữa sáng':
        return 'Bữa sáng';
      case 'lunch':
      case 'bữa trưa':
        return 'Bữa trưa';
      case 'dinner':
      case 'bữa tối':
        return 'Bữa tối';
      case 'snack':
      case 'ăn vặt':
        return 'Ăn vặt';
      default:
        final trimmed = raw?.trim();
        return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    }
  }

  Future<void> _updateRecipeFromAssistant({
    required String recipeId,
    required RecipeProposalSubmit draft,
  }) async {
    Recipe? existing;
    for (final r in _recipesController.recipes) {
      if (r.id == recipeId) {
        existing = r;
        break;
      }
    }
    existing ??= widget.mealRecipeRepository != null
        ? await widget.mealRecipeRepository!.getRecipe(recipeId)
        : await widget.settingsRepository.getRecipe(recipeId);
    if (existing == null) {
      throw StateError('Không tìm thấy công thức.');
    }
    final updated = existing.copyWith(
      name: draft.name,
      description: draft.description,
      mealType: _localizeRecipeMealType(draft.mealType) ?? existing.mealType,
      prepTimeMinutes: draft.prepTimeMinutes ?? existing.prepTimeMinutes,
      servings: draft.servings ?? existing.servings,
      structuredIngredients: draft.ingredients.isNotEmpty
          ? draft.ingredients
          : existing.structuredIngredients,
      ingredients: draft.ingredients.isNotEmpty
          ? draft.ingredients.map((i) => i.displayLabel).toList()
          : existing.ingredients,
      instructions: draft.steps.isNotEmpty
          ? draft.steps
          : existing.instructions,
    );
    await _recipesController.updateRecipe(updated);
    if (mounted) {
      await _recipesController.load();
      _homeController.load();
    }
  }

  /// Mở màn Tủ lạnh như từ tab Gia đình. Dùng context của shell vì màn gọi mở
  /// chat có thể đã bị đóng.
  void _openFridge() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => FridgeScreen(
          controller: _fridgeController,
          onOpenReminders: () => Navigator.of(routeContext).push<void>(
            MaterialPageRoute<void>(
              builder: (remindersContext) => RemindersScreen(
                controller: _fridgeController,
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
            homeController: _homeController,
            fridgeController: _fridgeController,
            mealPlanController: _mealPlanController,
            settingsController: _settingsController,
            tasksController: _tasksController,
          ),
          FamilyScreen(
            familySpacesController: _familySpacesController,
            fridgeController: _fridgeController,
            mealPlanController: _mealPlanController,
            tasksController: _tasksController,
            settingsController: _settingsController,
          ),
          RecipeLibraryScreen(recipesController: _recipesController),
          const SettingsScreen(),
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
