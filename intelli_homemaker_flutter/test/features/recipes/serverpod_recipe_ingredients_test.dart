import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/serverpod_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_draft.dart';

class _FoodItems extends Fake implements EndpointFoodItem {
  @override
  Future<List<FoodItem>> search({
    String? query,
    int? limit,
    int? offset,
  }) async => [
    FoodItem(
      id: UuidValue.fromString('018e0000-0000-7000-8000-0000000000f1'),
      name: 'Cá lóc',
    ),
  ];
}

class _Recipes extends Fake implements EndpointMealRecipe {
  final List<MealRecipe> created = [];

  @override
  Future<MealRecipe> create(MealRecipe recipe) async {
    created.add(recipe);
    return recipe.copyWith(
      id: UuidValue.fromString('018e0000-0000-7000-8000-0000000000a1'),
    );
  }
}

class _Client extends Fake implements Client {
  @override
  final EndpointFoodItem foodItem = _FoodItems();

  @override
  final _Recipes mealRecipe = _Recipes();
}

void main() {
  late _Client client;
  late ServerpodMealRecipeRepository repository;

  setUp(() {
    client = _Client();
    repository = ServerpodMealRecipeRepository(client: client);
  });

  test('không có nguyên liệu thì từ chối, không tự gắn món khác', () async {
    await expectLater(
      repository.createRecipe(
        const RecipeDraft(
          name: 'Trứng hấp',
          mealType: 'Bữa tối',
          ingredients: [],
          instructions: ['Đánh trứng', 'Hấp 10 phút'],
        ),
      ),
      throwsStateError,
    );
    expect(client.mealRecipe.created, isEmpty);
  });

  test('nguyên liệu có trong danh mục vẫn lưu được', () async {
    await repository.createRecipe(
      const RecipeDraft(
        name: 'Canh chua',
        mealType: 'Bữa tối',
        ingredients: ['2 Cá lóc'],
        instructions: ['Nấu cá'],
      ),
    );
    final saved = client.mealRecipe.created.single.ingredients.single;
    expect(saved.foodItem?.name, 'Cá lóc');
    expect(saved.quantity, 2);
  });
}
