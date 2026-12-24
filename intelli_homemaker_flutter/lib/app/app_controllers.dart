import 'package:flutter/foundation.dart';

import '../features/family/application/family_spaces_controller.dart';
import '../features/family/data/family_repository.dart';
import '../features/family/data/mock_family_repository.dart';
import '../features/fridge/application/fridge_controller.dart';
import '../features/fridge/data/food_catalog_repository.dart';
import '../features/fridge/data/fridge_repository.dart';
import '../features/home/application/home_controller.dart';
import '../features/home/data/home_repository.dart';
import '../features/home/data/mock_home_repository.dart';
import '../features/meal_plan/application/meal_plan_controller.dart';
import '../features/meal_plan/data/meal_plan_repository.dart';
import '../features/recipes/application/recipes_controller.dart';
import '../features/recipes/data/meal_recipe_repository.dart';
import '../features/recipes/data/mock_meal_recipe_repository.dart';
import '../features/recipes/data/recipe_image_repository.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/tasks/application/tasks_controller.dart';
import '../features/tasks/data/task_repository.dart';

/// Tạo các controller của app đã đăng nhập, tải dữ liệu lần đầu và tải lại
/// khi đổi gia đình. [AppShell] chỉ giữ điều hướng.
class AppControllers {
  AppControllers({
    required FridgeRepository fridgeRepository,
    required MealPlanRepository mealPlanRepository,
    required TaskRepository taskRepository,
    required SettingsRepository settingsRepository,
    FamilyRepository? familyRepository,
    FoodCatalogRepository? foodCatalogRepository,
    MealRecipeRepository? mealRecipeRepository,
    RecipeImageRepository? recipeImageRepository,
    HomeRepository? homeRepository,
    this.onActiveFamilyChanged,
    this.onFamilyChanged,
  }) : taskRepository = taskRepository,
       mealRecipeRepository =
           mealRecipeRepository ?? MockMealRecipeRepository(),
       family = FamilySpacesController(
         repository: familyRepository ?? MockFamilyRepository(),
       ),
       fridge = FridgeController(
         repository: fridgeRepository,
         catalogRepository: foodCatalogRepository,
       ),
       mealPlan = MealPlanController(repository: mealPlanRepository),
       tasks = TasksController(repository: taskRepository),
       settings = SettingsController(repository: settingsRepository),
       home = HomeController(
         repository:
             homeRepository ??
             MockHomeRepository(
               taskRepository: taskRepository,
               fridgeRepository: fridgeRepository,
               mealPlanRepository: mealPlanRepository,
               settingsRepository: settingsRepository,
             ),
       ) {
    recipes = RecipesController(
      mealRecipeRepository: this.mealRecipeRepository,
      imageRepository:
          recipeImageRepository ?? const OfflineRecipeImageRepository(),
      foodCatalogRepository: foodCatalogRepository,
      activeFamilyIdProvider: familyRepository != null
          ? () => family.selectedSpaceId
          : null,
    );
    family.addListener(_onFamilySpaceChanged);
    family.load();
    fridge.load();
    mealPlan.load();
    tasks.load();
    settings.load();
    recipes.load();
    home.load();
  }

  final FamilySpacesController family;
  final FridgeController fridge;
  final MealPlanController mealPlan;
  final TasksController tasks;
  final SettingsController settings;
  late final RecipesController recipes;
  final HomeController home;
  final TaskRepository taskRepository;
  final MealRecipeRepository mealRecipeRepository;

  /// Báo gia đình đang chọn cho nơi nối phụ thuộc (repository đọc nó).
  final void Function(String? familyId)? onActiveFamilyChanged;

  /// Chạy khi đổi gia đình, trước khi tải lại dữ liệu.
  final VoidCallback? onFamilyChanged;

  String? _lastSpaceId;
  List<int> _lastMemberIds = const [];

  List<int> _memberIds() =>
      family.members.map((m) => m.appUserId).toList(growable: false);

  void _onFamilySpaceChanged() {
    final currentId = family.selectedSpaceId;
    final currentMemberIds = _memberIds();
    if (currentId != _lastSpaceId) {
      _lastSpaceId = currentId;
      _lastMemberIds = currentMemberIds;
      onActiveFamilyChanged?.call(currentId);
      onFamilyChanged?.call();
      fridge.load();
      mealPlan.load();
      tasks.load();
      recipes.setFamilyId(currentId);
      recipes.load();
      home.load();
      return;
    }

    if (!listEquals(currentMemberIds, _lastMemberIds)) {
      _lastMemberIds = currentMemberIds;
      tasks.refreshAssignees();
    }
  }

  void dispose() {
    onActiveFamilyChanged?.call(null);
    family.removeListener(_onFamilySpaceChanged);
    fridge.dispose();
    mealPlan.dispose();
    tasks.dispose();
    settings.dispose();
    recipes.dispose();
    home.dispose();
    family.dispose();
  }
}
