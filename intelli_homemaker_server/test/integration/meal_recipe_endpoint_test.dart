import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given MealRecipeEndpoint', (sessionBuilder, endpoints) {
    Future<FoodItem> seedFood(String name) {
      final session = sessionBuilder.build();
      return FoodItem.db.insertRow(session, FoodItem(name: name));
    }

    MealRecipe recipeOf(
      List<FoodItemInstance> ingredients, [
      List<String> steps = const ['Nấu chín'],
    ]) {
      return MealRecipe(
        ingredients: ingredients,
        step: [for (final s in steps) MealRecipeStep(description: s)],
      );
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.mealRecipe.list(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('when creating then ingredients use data from the database', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);

      final created = await endpoints.mealRecipe.create(
        user.session,
        recipeOf(
          [
            // Client gửi tên giả; server phải ghi đè bằng dữ liệu thật.
            FoodItemInstance(
              foodItem: FoodItem(id: egg.id, name: 'FAKE'),
              quantity: 2,
            ),
          ],
          ['  Đập trứng  '],
        ),
      );

      expect(created.id, isNotNull);
      expect(created.ingredients.single.foodItem!.name, 'Egg');
      expect(created.ingredients.single.quantity, 2);
      expect(created.step.single.description, 'Đập trứng');
      expect(
        (await endpoints.mealRecipe.getById(user.session, created.id!)).id,
        created.id,
      );
    });

    final missingId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000000',
    );

    test('when food does not exist then validation error', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.mealRecipe.create(
          user.session,
          recipeOf([
            FoodItemInstance(
              foodItem: FoodItem(id: missingId, name: 'Ghost'),
              quantity: 1,
            ),
          ]),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test(
      'when FoodItemInstance has no food or bad quantity then validation error',
      () async {
        final egg = await seedFood('Egg');
        final user = await signedInAs(sessionBuilder);

        for (final bad in [
          FoodItemInstance(quantity: 1),
          FoodItemInstance(foodItem: egg, quantity: 0),
          FoodItemInstance(foodItem: egg, quantity: -1),
        ]) {
          await expectLater(
            endpoints.mealRecipe.create(user.session, recipeOf([bad])),
            throwsA(isA<ValidationException>()),
          );
        }
      },
    );

    test(
      'when ingredients or steps are empty/blank then validation error',
      () async {
        final egg = await seedFood('Egg');
        final user = await signedInAs(sessionBuilder);
        final ok = FoodItemInstance(foodItem: egg, quantity: 1);

        for (final bad in [
          recipeOf([]),
          recipeOf([ok], []),
          recipeOf([ok], ['   ']),
        ]) {
          await expectLater(
            endpoints.mealRecipe.create(user.session, bad),
            throwsA(isA<ValidationException>()),
          );
        }
      },
    );

    test('when too many steps then validation error', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.mealRecipe.create(
          user.session,
          recipeOf(
            [FoodItemInstance(foodItem: egg, quantity: 1)],
            List.filled(101, 'Bước'),
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when recipe does not exist then not found', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.mealRecipe.getById(user.session, missingId),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when listing then newest recipe comes first', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);
      final first = await endpoints.mealRecipe.create(
        user.session,
        recipeOf([FoodItemInstance(foodItem: egg, quantity: 1)], ['Một']),
      );
      final second = await endpoints.mealRecipe.create(
        user.session,
        recipeOf([FoodItemInstance(foodItem: egg, quantity: 1)], ['Hai']),
      );

      final list = await endpoints.mealRecipe.list(user.session, limit: 10);

      expect(list.map((r) => r.id), [second.id, first.id]);
    });

    test('when creating then creatorId is assigned to current user', () async {
      final egg = await seedFood('Egg');
      final user = await signedInAs(sessionBuilder);

      final created = await endpoints.mealRecipe.create(
        user.session,
        MealRecipe(
          name: 'Trứng ốp la',
          ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
          step: [MealRecipeStep(description: 'Chiên trứng')],
        ),
      );

      expect(created.name, 'Trứng ốp la');
      expect(created.creatorId, isNotNull);
    });

    test('update: creator can update, other user is forbidden', () async {
      final egg = await seedFood('Egg');
      final author = await signedInAs(sessionBuilder);
      final stranger = await signedInAs(sessionBuilder);

      final created = await endpoints.mealRecipe.create(
        author.session,
        MealRecipe(
          name: 'Món cũ',
          prepTimeMinutes: 15,
          ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
          step: [MealRecipeStep(description: 'Nấu')],
        ),
      );

      // Stranger cannot update
      await expectLater(
        endpoints.mealRecipe.update(
          stranger.session,
          created.copyWith(name: 'Hacked'),
        ),
        throwsA(isA<ForbiddenException>()),
      );

      // Author can update
      final updated = await endpoints.mealRecipe.update(
        author.session,
        created.copyWith(name: 'Món mới', prepTimeMinutes: 30),
      );
      expect(updated.name, 'Món mới');
      expect(updated.prepTimeMinutes, 30);
    });

    test('delete: creator can delete, other user is forbidden', () async {
      final egg = await seedFood('Egg');
      final author = await signedInAs(sessionBuilder);
      final stranger = await signedInAs(sessionBuilder);

      final created = await endpoints.mealRecipe.create(
        author.session,
        MealRecipe(
          name: 'Món xóa',
          ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
          step: [MealRecipeStep(description: 'Nấu')],
        ),
      );

      // Stranger cannot delete
      await expectLater(
        endpoints.mealRecipe.delete(stranger.session, created.id!),
        throwsA(isA<ForbiddenException>()),
      );

      // Author can delete
      await endpoints.mealRecipe.delete(author.session, created.id!);
      await expectLater(
        endpoints.mealRecipe.getById(author.session, created.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('listMine: only returns recipes created by caller', () async {
      final egg = await seedFood('Egg');
      final userA = await signedInAs(sessionBuilder);
      final userB = await signedInAs(sessionBuilder);

      final recipeA = await endpoints.mealRecipe.create(
        userA.session,
        MealRecipe(
          name: 'Recipe A',
          ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
          step: [MealRecipeStep(description: 'Step A')],
        ),
      );
      await endpoints.mealRecipe.create(
        userB.session,
        MealRecipe(
          name: 'Recipe B',
          ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
          step: [MealRecipeStep(description: 'Step B')],
        ),
      );

      final mineA = await endpoints.mealRecipe.listMine(userA.session);
      expect(mineA.map((r) => r.id), contains(recipeA.id));
      expect(mineA.every((r) => r.creatorId == recipeA.creatorId), isTrue);
    });

    test(
      'bookmarks: saveBookmark, listSaved, removeBookmark lifecycle',
      () async {
        final egg = await seedFood('Egg');
        final author = await signedInAs(sessionBuilder);
        final reader = await signedInAs(sessionBuilder);

        final recipe = await endpoints.mealRecipe.create(
          author.session,
          MealRecipe(
            name: 'Bookmark recipe',
            isPublic: true,
            ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
            step: [MealRecipeStep(description: 'Step')],
          ),
        );

        // Initially saved is empty
        expect(await endpoints.mealRecipe.listSaved(reader.session), isEmpty);

        // Save bookmark
        final saved = await endpoints.mealRecipe.saveBookmark(
          reader.session,
          recipe.id!,
        );
        expect(saved, isTrue);

        final savedList = await endpoints.mealRecipe.listSaved(reader.session);
        expect(savedList.length, 1);
        expect(savedList.first.id, recipe.id);

        // Remove bookmark
        final removed = await endpoints.mealRecipe.removeBookmark(
          reader.session,
          recipe.id!,
        );
        expect(removed, isTrue);
        expect(await endpoints.mealRecipe.listSaved(reader.session), isEmpty);
      },
    );

    test('list and getById resolve creatorName from user profile', () async {
      final egg = await seedFood('Egg');
      final chef = await signedInAs(sessionBuilder);
      await endpoints.userProfile.changeFullName(chef.session, 'Cô Lan');

      final created = await endpoints.mealRecipe.create(
        chef.session,
        MealRecipe(
          name: 'Trứng chiên hành',
          isPublic: true,
          ingredients: [FoodItemInstance(foodItem: egg, quantity: 2)],
          step: [MealRecipeStep(description: 'Đánh trứng và chiên vàng')],
        ),
      );
      expect(created.creatorName, 'Cô Lan');

      final fetched = await endpoints.mealRecipe.getById(
        chef.session,
        created.id!,
      );
      expect(fetched.creatorName, 'Cô Lan');

      final publicRecipes = await endpoints.mealRecipe.listPublic(chef.session);
      expect(
        publicRecipes.firstWhere((r) => r.id == created.id).creatorName,
        'Cô Lan',
      );
    });

    test(
      'listFamily and create require membership when familyGroupId is set',
      () async {
        final egg = await seedFood('Egg');
        final member = await signedInAs(sessionBuilder);
        final outsider = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          member.session,
          'Gia đình Bếp Việt',
        );

        final created = await endpoints.mealRecipe.create(
          member.session,
          MealRecipe(
            name: 'Canh rau ngót',
            familyGroupId: group.id,
            ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
            step: [MealRecipeStep(description: 'Nấu canh')],
          ),
        );
        expect(created.familyGroupId, group.id);

        final familyList = await endpoints.mealRecipe.listFamily(
          member.session,
          group.id!,
        );
        expect(familyList.map((r) => r.id), contains(created.id));

        await expectLater(
          endpoints.mealRecipe.listFamily(outsider.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );

        await expectLater(
          endpoints.mealRecipe.create(
            outsider.session,
            MealRecipe(
              name: 'Món lậu',
              familyGroupId: group.id,
              ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
              step: [MealRecipeStep(description: 'Thử')],
            ),
          ),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test(
      'private recipes are hidden from list, getById, and saveBookmark for non-owners',
      () async {
        final egg = await seedFood('Egg');
        final owner = await signedInAs(sessionBuilder);
        final stranger = await signedInAs(sessionBuilder);
        final adminUser = await signedInAs(
          sessionBuilder,
          scopes: {Scope.admin},
        );

        final priv = await endpoints.mealRecipe.create(
          owner.session,
          MealRecipe(
            name: 'Bí kíp riêng tư',
            isPublic: false,
            ingredients: [FoodItemInstance(foodItem: egg, quantity: 1)],
            step: [MealRecipeStep(description: 'Giữ bí mật')],
          ),
        );

        // Chủ sở hữu và Admin xem được
        expect(
          (await endpoints.mealRecipe.getById(owner.session, priv.id!)).id,
          priv.id,
        );
        expect(
          (await endpoints.mealRecipe.list(owner.session)).map((r) => r.id),
          contains(priv.id),
        );
        expect(
          (await endpoints.mealRecipe.getById(adminUser.session, priv.id!)).id,
          priv.id,
        );

        // Người lạ bị chặn ở getById, saveBookmark và không thấy trong list
        await expectLater(
          endpoints.mealRecipe.getById(stranger.session, priv.id!),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.mealRecipe.saveBookmark(stranger.session, priv.id!),
          throwsA(isA<ForbiddenException>()),
        );
        expect(
          (await endpoints.mealRecipe.list(stranger.session)).map((r) => r.id),
          isNot(contains(priv.id)),
        );
      },
    );
  });

  withServerpod(
    'Given MealRecipeEndpoint with parallel calls',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test(
        'when a recipe is saved several times at once then one bookmark exists',
        () async {
          final user = await signedInAs(sessionBuilder);
          final session = sessionBuilder.build();
          addTearDown(
            () => AuthUser.db.deleteWhere(
              session,
              where: (t) => t.id.equals(user.authUserId),
            ),
          );
          final appUser = await AppUser.db.insertRow(
            session,
            AppUser(authUserId: user.authUserId),
          );
          addTearDown(() => AppUser.db.deleteRow(session, appUser));
          final recipe = await MealRecipe.db.insertRow(
            session,
            MealRecipe(creatorId: appUser.id, ingredients: [], step: []),
          );
          addTearDown(() => MealRecipe.db.deleteRow(session, recipe));

          final results = await Future.wait([
            for (var i = 0; i < 5; i++)
              endpoints.mealRecipe.saveBookmark(user.session, recipe.id!),
          ]);

          expect(results, everyElement(isTrue));
          expect(
            await MealRecipeBookmark.db.count(
              session,
              where: (t) => t.recipeId.equals(recipe.id!),
            ),
            1,
          );
        },
      );
    },
  );
}
