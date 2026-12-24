import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/mock_meal_recipe_repository.dart';
import '../../support/recipe_fixtures.dart';
import 'package:intelli_homemaker_flutter/features/recipes/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_draft.dart';

class FailingRecipeRepository extends MockMealRecipeRepository {
  FailingRecipeRepository()
    : super(initialRecipes: seedRecipes, simulateLatency: false);

  bool shouldFailLoad = false;
  bool shouldFailMutation = false;

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) async {
    if (shouldFailLoad) throw Exception('Recipe load failed');
    return super.listMineRecipes(limit: limit, offset: offset);
  }

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    if (shouldFailMutation) throw Exception('Add recipe failed');
    return super.createRecipe(draft);
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    if (shouldFailMutation) throw Exception('Update recipe failed');
    return super.updateRecipe(recipe);
  }

  @override
  Future<void> deleteRecipe(String id) async {
    if (shouldFailMutation) throw Exception('Remove recipe failed');
    return super.deleteRecipe(id);
  }
}

void main() {
  group('RecipesController', () {
    late RecipesController controller;

    setUp(() {
      controller = RecipesController(
        mealRecipeRepository: MockMealRecipeRepository(
          initialRecipes: seedRecipes,
          simulateLatency: false,
        ),
      );
    });

    tearDown(() {
      controller.dispose();
    });

    test('initial load loads at least 3 recipes from repository', () async {
      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.recipes.length, greaterThanOrEqualTo(3));
    });

    test('add recipe validates non-empty recipe name', () async {
      await controller.load();
      final initialCount = controller.recipes.length;

      expect(
        () => controller.addRecipe(
          const RecipeDraft(
            name: '   ',
            mealType: 'Dinner',
            instructions: ['Cook it'],
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(controller.recipes.length, initialCount);
    });

    test('add recipe adds new recipe to controller', () async {
      await controller.load();
      final initialCount = controller.recipes.length;

      final added = await controller.addRecipe(
        const RecipeDraft(
          name: 'Canh chua cá lóc',
          mealType: 'Dinner',
          prepTimeMinutes: 30,
          ingredients: ['Cá lóc', 'Cà chua', 'Dứa', 'Đậu bắp'],
          instructions: ['Sơ chế cá', 'Nấu nước dùng', 'Thêm rau và cá'],
        ),
      );

      expect(added.name, 'Canh chua cá lóc');
      expect(added.mealType, 'Dinner');
      expect(controller.recipes.length, initialCount + 1);
      expect(controller.recipes.any((r) => r.id == added.id), isTrue);
    });

    test('select recipe loads recipe detail', () async {
      await controller.load();
      final target = controller.recipes.first;

      await controller.selectRecipe(target.id);
      expect(controller.selectedRecipe?.id, target.id);
      expect(controller.selectedRecipe?.ingredients.isNotEmpty, isTrue);
    });

    test('update recipe updates existing recipe and selectedRecipe', () async {
      await controller.load();
      final target = controller.recipes.first;
      await controller.selectRecipe(target.id);

      final updated = target.copyWith(
        name: 'Món ăn đã sửa tên',
        prepTimeMinutes: 45,
      );

      await controller.updateRecipe(updated);
      expect(controller.selectedRecipe?.name, 'Món ăn đã sửa tên');
      expect(
        controller.recipes.firstWhere((r) => r.id == target.id).name,
        'Món ăn đã sửa tên',
      );
    });

    test('remove recipe removes from list and clears selectedRecipe', () async {
      await controller.load();
      final target = controller.recipes.first;
      await controller.selectRecipe(target.id);

      await controller.removeRecipe(target.id);
      expect(controller.recipes.any((r) => r.id == target.id), isFalse);
      expect(controller.selectedRecipe, isNull);
    });

    test('load failure sets error message and allows retry', () async {
      final failingRepo = FailingRecipeRepository()..shouldFailLoad = true;
      final errorController = RecipesController(
        mealRecipeRepository: failingRepo,
      );

      await errorController.load();
      expect(errorController.errorMessage, isNotNull);
      expect(errorController.recipes, isEmpty);

      failingRepo.shouldFailLoad = false;
      await errorController.retry();
      expect(errorController.errorMessage, isNull);
      expect(errorController.recipes.isNotEmpty, isTrue);

      errorController.dispose();
    });

    test('mutation failure preserves recipes list', () async {
      final failingRepo = FailingRecipeRepository();
      final errorController = RecipesController(
        mealRecipeRepository: failingRepo,
      );
      await errorController.load();

      final initialRecipes = List.of(errorController.recipes);
      final target = initialRecipes.first;

      failingRepo.shouldFailMutation = true;
      await expectLater(
        errorController.removeRecipe(target.id),
        throwsException,
      );
      expect(errorController.recipes.length, initialRecipes.length);

      errorController.dispose();
    });
  });
}
