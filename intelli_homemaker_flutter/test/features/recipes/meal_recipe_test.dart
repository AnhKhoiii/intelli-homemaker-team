import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_food_catalog_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/mock_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/recipe_image_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/serverpod_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_ingredient.dart';

class _FailingRecipeImageRepository implements RecipeImageRepository {
  @override
  bool get isAvailable => true;

  @override
  Future<void> saveImage(String recipeId, Uint8List bytes) async =>
      throw Exception('Upload lỗi');

  @override
  Future<void> deleteImage(String recipeId) async =>
      throw Exception('Delete lỗi');
}

class RecordingMealRecipeRepository extends MockMealRecipeRepository {
  String? lastFamilyId;
  final List<String> bookmarked = [];
  final List<String> unbookmarked = [];

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) {
    lastFamilyId = familyId;
    return super.listFamilyRecipes(familyId, limit: limit, offset: offset);
  }

  @override
  Future<bool> bookmarkRecipe(String id) async {
    bookmarked.add(id);
    return super.bookmarkRecipe(id);
  }

  @override
  Future<bool> unbookmarkRecipe(String id) async {
    unbookmarked.add(id);
    return super.unbookmarkRecipe(id);
  }
}

class UnsupportedMealRecipeRepository implements MealRecipeRepository {
  @override
  bool get requiresCatalogSelection => false;

  @override
  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async => [];

  @override
  Future<Recipe?> getRecipe(String recipeId) async => null;

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    throw UnsupportedError(
      'Serverpod chưa lưu trữ đầy đủ metadata công thức (tên, khẩu phần, loại món). '
      'Cần mở rộng MealRecipe schema trước khi kích hoạt tạo từ client.',
    );
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    throw UnsupportedError(
      'Serverpod MealRecipe contract hiện chưa có API cập nhật. '
      'Chỉ có endpoint mealRecipe.list() và mealRecipe.getById().',
    );
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    throw UnsupportedError(
      'Serverpod MealRecipe contract hiện chưa có API xóa. '
      'Chỉ có endpoint mealRecipe.list() và mealRecipe.getById().',
    );
  }

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) =>
      listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset}) async => [];

  @override
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<bool> bookmarkRecipe(String id) async => false;

  @override
  Future<bool> unbookmarkRecipe(String id) async => false;
}

class FailingMealRecipeRepository implements MealRecipeRepository {
  @override
  bool get requiresCatalogSelection => false;

  @override
  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async {
    throw Exception('Server recipe list failed');
  }

  @override
  Future<Recipe?> getRecipe(String recipeId) async {
    throw Exception('Server recipe get failed');
  }

  @override
  Future<Recipe> createRecipe(RecipeDraft draft) async {
    throw UnsupportedError('Contract server chưa có API tạo');
  }

  @override
  Future<Recipe> updateRecipe(Recipe recipe) async {
    throw UnsupportedError('Contract server chưa có API cập nhật');
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    throw UnsupportedError('Contract server chưa có API xóa');
  }

  @override
  Future<List<Recipe>> listMineRecipes({int? limit, int? offset}) =>
      listRecipes(limit: limit, offset: offset);

  @override
  Future<List<Recipe>> listFamilyRecipes(
    String familyId, {
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<List<Recipe>> listSavedRecipes({int? limit, int? offset}) async => [];

  @override
  Future<List<Recipe>> listPublicRecipes({
    String? search,
    int? limit,
    int? offset,
  }) async => [];

  @override
  Future<bool> bookmarkRecipe(String id) async => false;

  @override
  Future<bool> unbookmarkRecipe(String id) async => false;
}

void main() {
  group('MockMealRecipeRepository', () {
    late MockMealRecipeRepository repository;

    setUp(() {
      repository = MockMealRecipeRepository();
    });

    test('listRecipes returns sample server-synced recipes', () async {
      final recipes = await repository.listRecipes();
      expect(recipes.length, greaterThanOrEqualTo(2));
      expect(recipes.first.name, isNotEmpty);
      expect(recipes.first.ingredients, isNotEmpty);
      expect(recipes.first.instructions, isNotEmpty);
    });

    test('getRecipe returns matching recipe by id', () async {
      final recipes = await repository.listRecipes();
      final target = recipes.first;

      final fetched = await repository.getRecipe(target.id);
      expect(fetched, isNotNull);
      expect(fetched?.name, target.name);
    });
  });

  group('ServerpodMealRecipeRepository contracts', () {
    test('ServerpodMealRecipeRepository implements MealRecipeRepository', () {
      final repository = ServerpodMealRecipeRepository(
        client: Client('http://localhost:8080/'),
      );
      expect(repository, isA<MealRecipeRepository>());
    });
  });

  group('RecipesController with MealRecipeRepository integration', () {
    late MockMealRecipeRepository mealRecipeRepo;
    late RecipesController controller;

    setUp(() async {
      mealRecipeRepo = MockMealRecipeRepository();
      controller = RecipesController(
        mealRecipeRepository: mealRecipeRepo,
      );
      await controller.load();
    });

    tearDown(() {
      controller.dispose();
    });

    test('requiresCatalogSelection follows the repository', () {
      expect(controller.requiresCatalogSelection, isFalse);
    });

    test('load populates recipes from mealRecipeRepository', () async {
      expect(controller.recipes, isNotEmpty);
      expect(controller.errorMessage, isNull);
    });

    test('selectRecipe fetches detail from mealRecipeRepository', () async {
      final target = controller.recipes.first;
      await controller.selectRecipe(target.id);

      expect(controller.selectedRecipe, isNotNull);
      expect(controller.selectedRecipe?.id, target.id);
    });

    test(
      'addRecipe throws UnsupportedError when mealRecipeRepository unsupported',
      () async {
        final unsupportedCtrl = RecipesController(
          mealRecipeRepository: UnsupportedMealRecipeRepository(),
        );
        await unsupportedCtrl.load();

        final draft = RecipeDraft(
          name: 'Phở bò',
          mealType: 'Bữa sáng',
          prepTimeMinutes: 45,
          servings: 2,
          ingredients: ['500g bánh phở'],
          instructions: ['Trần bánh phở'],
        );

        await expectLater(
          unsupportedCtrl.addRecipe(draft),
          throwsA(isA<UnsupportedError>()),
        );

        unsupportedCtrl.dispose();
      },
    );

    test(
      'updateRecipe throws UnsupportedError when mealRecipeRepository unsupported',
      () async {
        final unsupportedCtrl = RecipesController(
          mealRecipeRepository: UnsupportedMealRecipeRepository(),
        );
        await unsupportedCtrl.load();

        const recipe = Recipe(
          id: 'rec-1',
          name: 'Phở',
          mealType: 'Bữa sáng',
          prepTimeMinutes: 30,
          servings: 2,
          ingredients: [],
          instructions: [],
        );

        await expectLater(
          unsupportedCtrl.updateRecipe(recipe),
          throwsA(isA<UnsupportedError>()),
        );

        unsupportedCtrl.dispose();
      },
    );

    test(
      'removeRecipe throws UnsupportedError when mealRecipeRepository unsupported',
      () async {
        final unsupportedCtrl = RecipesController(
          mealRecipeRepository: UnsupportedMealRecipeRepository(),
        );
        await unsupportedCtrl.load();

        await expectLater(
          unsupportedCtrl.removeRecipe('rec-1'),
          throwsA(isA<UnsupportedError>()),
        );

        unsupportedCtrl.dispose();
      },
    );

    test(
      'handles list failure gracefully and populates errorMessage',
      () async {
        final failingCtrl = RecipesController(
          mealRecipeRepository: FailingMealRecipeRepository(),
        );
        await failingCtrl.load();

        expect(
          failingCtrl.errorMessage,
          contains('Không thể tải danh sách công thức'),
        );

        failingCtrl.dispose();
      },
    );

    test(
      'setScope(family) resolves activeFamilyIdProvider and toggleBookmark saves when not bookmarked',
      () async {
        final spyRepo = RecordingMealRecipeRepository();
        String? activeFamily = 'fam-1';
        final scopedCtrl = RecipesController(
          mealRecipeRepository: spyRepo,
          activeFamilyIdProvider: () => activeFamily,
        );

        await scopedCtrl.setScope(RecipeScope.family);
        expect(spyRepo.lastFamilyId, 'fam-1');
        expect(scopedCtrl.activeFamilyId, 'fam-1');

        scopedCtrl.setFamilyId('fam-2');
        await scopedCtrl.load();
        expect(spyRepo.lastFamilyId, 'fam-2');

        await scopedCtrl.toggleBookmark('rec-99', isBookmarked: false);
        expect(spyRepo.bookmarked, ['rec-99']);
        expect(spyRepo.unbookmarked, isEmpty);

        await scopedCtrl.toggleBookmark('rec-99', isBookmarked: true);
        expect(spyRepo.unbookmarked, ['rec-99']);

        scopedCtrl.dispose();
      },
    );

    test(
      'RecipeIngredient.parseEntry extracts quantity and clean food name for formatted strings',
      () {
        final p1 = RecipeIngredient.parseEntry(
          '1.0 Trứng',
        );
        expect(p1.quantity, 1.0);
        expect(p1.name, 'Trứng');

        final p2 = RecipeIngredient.parseEntry(
          '2,5 Thịt bò',
        );
        expect(p2.quantity, 2.5);
        expect(p2.name, 'Thịt bò');

        final p3 = RecipeIngredient.parseEntry(
          'Hành lá',
        );
        expect(p3.quantity, 1.0);
        expect(p3.name, 'Hành lá');
      },
    );

    test(
      'addRecipe and updateRecipe throw RecipeImageSyncException when image upload or delete fails',
      () async {
        final ctrl = RecipesController(
          mealRecipeRepository: mealRecipeRepo,
          imageRepository: _FailingRecipeImageRepository(),
        );
        await ctrl.load();

        await expectLater(
          ctrl.addRecipe(
            RecipeDraft(
              name: 'Trứng hấp',
              mealType: 'Bữa sáng',
              ingredients: const ['Trứng'],
              instructions: const ['Hấp chín'],
              imageBytes: Uint8List.fromList([1, 2, 3]),
            ),
          ),
          throwsA(isA<RecipeImageSyncException>()),
        );
        // Metadata đã được lưu và thêm vào danh sách
        expect(ctrl.recipes.any((r) => r.name == 'Trứng hấp'), isTrue);

        final target = ctrl.recipes.first;
        await expectLater(
          ctrl.updateRecipe(target, removeImage: true),
          throwsA(isA<RecipeImageSyncException>()),
        );

        ctrl.dispose();
      },
    );

    test(
      'RecipeIngredient formats/parses decimal quantity and syncs RecipeDraft.normalized()',
      () {
        expect(RecipeIngredient.parseQuantity('1,5'), 1.5);
        expect(RecipeIngredient.parseQuantity('0'), isNull);

        const ing = RecipeIngredient(
          foodItemId: 'food_1',
          name: 'Trứng gà',
          quantity: 2.0,
          unitName: 'quả',
        );
        expect(ing.displayLabel, '2 quả Trứng gà');

        const decIng = RecipeIngredient(
          foodItemId: 'food_2',
          name: 'Thịt bò',
          quantity: 0.5,
          unitName: 'kg',
        );
        expect(decIng.displayLabel, '0.5 kg Thịt bò');

        final normalized = const RecipeDraft(
          name: 'Trứng hấp thịt',
          mealType: 'Bữa tối',
          structuredIngredients: [ing, decIng],
        ).normalized();

        expect(normalized.structuredIngredients.length, 2);
        expect(normalized.ingredients, ['2 quả Trứng gà', '0.5 kg Thịt bò']);
      },
    );

    test(
      'RecipesController.loadIngredientOptions loads catalog foods and measuring units',
      () async {
        final ctrl = RecipesController(
          mealRecipeRepository: mealRecipeRepo,
          foodCatalogRepository: MockFoodCatalogRepository(),
        );
        final options = await ctrl.loadIngredientOptions();
        expect(options.foods, isNotEmpty);
        expect(options.units, isNotEmpty);
        ctrl.dispose();
      },
    );
  });
}
