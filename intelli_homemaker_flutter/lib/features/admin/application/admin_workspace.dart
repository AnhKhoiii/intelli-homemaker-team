import 'package:flutter/foundation.dart';

import '../data/admin_repositories.dart';
import 'admin_categories_controller.dart';
import 'admin_foods_controller.dart';
import 'admin_image_service.dart';
import 'admin_list_controller.dart';
import 'admin_recipes_controller.dart';
import 'admin_users_controller.dart';

/// Gom controller của các mảng quản trị và nối chúng với nhau.
class AdminWorkspace {
  AdminWorkspace({
    required AdminUserRepository users,
    required AdminFoodRepository foods,
    required AdminCategoryRepository categories,
    required AdminUnitRepository units,
    required AdminRecipeRepository recipes,
    required AdminImageRepository images,
  }) : imageService = AdminImageService(images) {
    this.users = AdminUsersController(repository: users);
    this.foods = AdminFoodsController(
      repository: foods,
      units: units,
      images: imageService,
    );
    this.categories = AdminCategoriesController(
      repository: categories,
      images: imageService,
    );
    this.categories.onCategoriesChanged = this.foods.load;
    this.recipes = AdminRecipesController(repository: recipes);
  }

  late final AdminUsersController users;
  late final AdminFoodsController foods;
  late final AdminCategoriesController categories;
  late final AdminRecipesController recipes;
  final AdminImageService imageService;

  List<AdminListController> get controllers => [
    users,
    foods,
    categories,
    recipes,
  ];

  Listenable get changes => Listenable.merge(controllers);

  Future<void> loadAll() => Future.wait(controllers.map((c) => c.load()));

  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
  }
}
