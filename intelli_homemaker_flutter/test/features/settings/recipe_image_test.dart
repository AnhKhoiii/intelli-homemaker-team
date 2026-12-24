import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/widgets/recipe_card.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/widgets/recipe_form.dart';
import 'package:intelli_homemaker_flutter/shared/utils/app_image_cache.dart';

void main() {
  group('Recipe image widget tests', () {
    testWidgets('removing an image sends a removal request', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      RecipeDraft? saved;
      const recipe = Recipe(id: 'test', name: 'Món ăn', mealType: 'Bữa sáng');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeForm(
              initialRecipe: recipe,
              onClose: () {},
              onSave: (draft) async {
                saved = draft;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tải ảnh món ăn lên'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bánh kếp (Pancakes)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Lưu thay đổi'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pump();
      expect(saved?.removeImage, isTrue);
    });
    testWidgets('RecipeForm displays image upload button and opens picker', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeForm(
              onClose: () {},
              onSave: (draft) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tải ảnh món ăn lên'), findsOneWidget);

      await tester.tap(find.text('Tải ảnh món ăn lên'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn ảnh món ăn'), findsOneWidget);
    });

    testWidgets('RecipeCard renders memory image when cache has recipe image', (
      tester,
    ) async {
      const recipeId = 'test-recipe-img-1';
      final dummyBytes = Uint8List.fromList([
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
        0,
        0,
        0,
        13,
        73,
        72,
        68,
        82,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
        8,
        6,
        0,
        0,
        0,
        31,
        21,
        196,
        137,
        0,
        0,
        0,
        10,
        73,
        68,
        65,
        84,
        120,
        156,
        99,
        0,
        1,
        0,
        0,
        5,
        0,
        1,
        13,
        10,
        45,
        180,
        0,
        0,
        0,
        0,
        73,
        69,
        78,
        68,
        174,
        66,
        96,
        130,
      ]);
      AppImageCache.setMealRecipeImage(recipeId, dummyBytes);

      const recipe = Recipe(
        id: recipeId,
        name: 'Trứng chiên',
        mealType: 'Breakfast',
        ingredients: ['Trứng'],
        instructions: ['Chiên chín'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: recipe,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Trứng chiên'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });
  });
}
