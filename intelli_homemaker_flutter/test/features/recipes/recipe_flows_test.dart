import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/food_catalog_item.dart';
import 'package:intelli_homemaker_flutter/features/recipes/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/mock_meal_recipe_repository.dart';
import '../../support/recipe_fixtures.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:intelli_homemaker_flutter/features/recipes/presentation/widgets/recipe_form.dart';
import 'package:intelli_homemaker_flutter/features/share/presentation/recipe_library_screen.dart';

Widget createRecipeLibraryApp({
  required RecipesController recipesController,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: RecipeLibraryScreen(
      recipesController: recipesController,
    ),
  );
}

void main() {
  testWidgets(
    'recipe discovery is visible without relying on an icon tooltip',
    (tester) async {
      final controller = RecipesController(
        mealRecipeRepository: MockMealRecipeRepository(
          initialRecipes: seedRecipes,
          simulateLatency: false,
        ),
      );
      addTearDown(controller.dispose);
      await controller.load();
      await tester.pumpWidget(
        createRecipeLibraryApp(recipesController: controller),
      );
      await tester.pumpAndSettle();
      expect(find.text('Khám phá công thức'), findsOneWidget);
    },
  );
  group('Recipe flows in RecipeLibrary', () {
    late RecipesController recipesController;

    setUp(() {
      recipesController = RecipesController(
        mealRecipeRepository: MockMealRecipeRepository(
          initialRecipes: seedRecipes,
          simulateLatency: false,
        ),
      );
    });

    tearDown(() {
      recipesController.dispose();
    });

    testWidgets('tapping recipe card navigates to recipe detail screen', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(RecipeCard, 'Lemon Risotto'));
      await tester.pumpAndSettle();

      expect(find.text('Nguyên liệu'), findsOneWidget);
      expect(find.text('Cách làm'), findsOneWidget);
      expect(find.text('Của Minh Châu'), findsOneWidget);
      expect(find.text('Gạo arborio'), findsOneWidget);
    });

    testWidgets('adds recipe via form from RecipeLibrary screen', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      final addRecipeBtn = find.text('Tạo công thức');
      expect(addRecipeBtn, findsOneWidget);
      await tester.tap(addRecipeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Thêm công thức'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'Súp gà ngô non',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Lưu công thức'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Lưu công thức'));
      await tester.pumpAndSettle();

      expect(find.text('Thêm công thức'), findsNothing);
      expect(find.text('Súp gà ngô non'), findsOneWidget);
    });

    testWidgets('edits recipe from recipe detail screen', (tester) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(RecipeCard, 'Lemon Risotto'));
      await tester.pumpAndSettle();

      // Tap edit button in detail
      final editBtn = find.byTooltip('Chỉnh sửa công thức');
      expect(editBtn, findsOneWidget);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.text('Sửa công thức'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Lemon Risotto Đặc Biệt',
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Lưu thay đổi'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(find.text('Lemon Risotto Đặc Biệt'), findsWidgets);
    });

    testWidgets('deleting recipe from detail confirms and pops back to list', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(RecipeCard, 'Lemon Risotto'));
      await tester.pumpAndSettle();

      final deleteBtn = find.byTooltip('Xóa công thức');
      expect(deleteBtn, findsOneWidget);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(find.text('Xác nhận xóa?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Xóa'));
      await tester.pumpAndSettle();

      // Back on RecipeLibrary overview, recipe is gone
      expect(find.text('Chia sẻ & công thức'), findsOneWidget);
      expect(find.text('Lemon Risotto'), findsNothing);
    });

    testWidgets('renders 3 scope tabs and switches scope on tap', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Của tôi'), findsOneWidget);
      expect(find.text('Gia đình'), findsOneWidget);
      expect(find.text('Đã lưu'), findsOneWidget);
      expect(recipesController.currentScope, RecipeScope.mine);

      await tester.tap(find.text('Gia đình'));
      await tester.pumpAndSettle();

      expect(recipesController.currentScope, RecipeScope.family);
    });

    testWidgets('tapping explore button opens explore recipes screen', (
      tester,
    ) async {
      await recipesController.load();

      await tester.pumpWidget(
        createRecipeLibraryApp(
          recipesController: recipesController,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.explore_outlined),
        ),
        findsNothing,
      );
      final exploreBtn = find.text('Khám phá công thức');
      expect(exploreBtn, findsOneWidget);
      await tester.tap(exploreBtn);
      await tester.pumpAndSettle();

      expect(find.text('Khám phá công thức'), findsOneWidget);
      expect(find.text('Tìm công thức cộng đồng'), findsOneWidget);
    });

    testWidgets(
      'RecipeForm builds structured ingredients from catalog with quantity and unit',
      (tester) async {
        RecipeDraft? savedDraft;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: RecipeForm(
                requireCatalogSelection: true,
                loadIngredientOptions: () async => (
                  foods: const [
                    FoodCatalogItem(
                      id: 'food_egg',
                      name: 'Trứng gà',
                      categoryName: 'Trứng & sữa',
                      unitName: 'quả',
                      tracksQuantity: true,
                      iconKey: 'egg',
                    ),
                    FoodCatalogItem(
                      id: 'food_beef',
                      name: 'Thịt bò',
                      categoryName: 'Thịt',
                      unitName: 'kg',
                      tracksQuantity: true,
                      iconKey: 'chicken',
                    ),
                  ],
                  units: const ['quả', 'kg', 'g'],
                ),
                onClose: () {},
                onSave: (draft) async {
                  savedDraft = draft;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).first,
          'Trứng chiên',
        );
        await tester.scrollUntilVisible(
          find.text('Thêm nguyên liệu'),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Thêm nguyên liệu'));
        await tester.pumpAndSettle();

        expect(find.text('Chọn nguyên liệu từ danh mục'), findsOneWidget);
        await tester.tap(find.text('Trứng gà'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Số lượng'),
          '2,5',
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Lưu công thức'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Lưu công thức'));
        await tester.pumpAndSettle();

        expect(savedDraft, isNotNull);
        expect(savedDraft!.structuredIngredients.length, 1);
        final ing = savedDraft!.structuredIngredients.first;
        expect(ing.foodItemId, 'food_egg');
        expect(ing.name, 'Trứng gà');
        expect(ing.quantity, 2.5);
        expect(ing.unitName, 'quả');
        expect(savedDraft!.ingredients, ['2.5 quả Trứng gà']);
      },
    );
  });
}
