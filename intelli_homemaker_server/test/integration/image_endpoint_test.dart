import 'dart:typed_data';

import 'package:intelli_homemaker_server/src/endpoints/image_endpoint.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'support/storage_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Concurrent image writes', (sessionBuilder, endpoints) {
    test('uploads do not overwrite each other', () async {
      final session = sessionBuilder.build();
      ensureDataCloudStorage(session);
      final images = ImageService();
      final prefix =
          'FoodItem/concurrent-${DateTime.now().microsecondsSinceEpoch}';
      try {
        final paths = await Future.wait([
          for (var i = 0; i < 8; i++)
            images.saveNewVersion(session, prefix: prefix, data: fakePng()),
        ]);
        expect(paths.toSet(), hasLength(8));
        expect(await images.deleteAll(session, prefix), 5);
      } finally {
        await images.deleteAll(session, prefix);
      }
    });
  }, rollbackDatabase: RollbackDatabase.disabled);

  withServerpod('Given ImageEndpoint', (sessionBuilder, endpoints) {
    final images = ImageService();
    final missingId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000000',
    );

    Session rawSession() {
      final session = sessionBuilder.build();
      ensureDataCloudStorage(session);
      return session;
    }

    Future<SignedInUser> admin() {
      rawSession();
      return signedInAs(sessionBuilder, scopes: {Scope.admin});
    }

    Future<FoodItem> seedFood([String name = 'Egg']) {
      return FoodItem.db.insertRow(rawSession(), FoodItem(name: name));
    }

    Future<Category> seedCategory([String name = 'Protein']) {
      return Category.db.insertRow(rawSession(), Category(name: name));
    }

    test(
      'ImageEndpoint has logSessions disabled to prevent terminal base64 log lag',
      () {
        final endpoint = ImageEndpoint();
        expect(endpoint.logSessions, isFalse);
      },
    );

    group('permissions', () {
      test('when unauthenticated then calls are rejected', () async {
        rawSession();

        await expectLater(
          endpoints.image.createUserAvatar(sessionBuilder, fakePng()),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      });

      test(
        'when user is not admin then food and category are forbidden',
        () async {
          final food = await seedFood();
          final category = await seedCategory();
          final user = await signedInAs(sessionBuilder);

          await expectLater(
            endpoints.image.createFoodItemImage(
              user.session,
              food.id!,
              fakePng(),
            ),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.deleteFoodItemImage(user.session, food.id!),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.createCategoryImage(
              user.session,
              category.id!,
              fakePng(),
            ),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.deleteCategoryImage(user.session, category.id!),
            throwsA(isA<ForbiddenException>()),
          );
        },
      );
    });

    group('food item image', () {
      test(
        'when admin creates then path is FoodItem/<uuid>/<version>',
        () async {
          final boss = await admin();
          final food = await seedFood();

          final first = await endpoints.image.createFoodItemImage(
            boss.session,
            food.id!,
            fakePng(32),
          );
          final second = await endpoints.image.createFoodItemImage(
            boss.session,
            food.id!,
            fakePng(48),
          );

          expect(first, 'FoodItem/${food.id!.uuid}/1');
          expect(second, 'FoodItem/${food.id!.uuid}/2');
          final session = rawSession();
          expect(
            await images.latestPath(session, ImagePaths.foodItem(food.id!)),
            second,
          );
          final stored = await session.storage.retrieveFile(
            storageId: ImageService.storageId,
            path: second,
          );
          expect(stored.lengthInBytes, 48);
        },
      );

      test('when food does not exist then not found', () async {
        final boss = await admin();

        await expectLater(
          endpoints.image.createFoodItemImage(
            boss.session,
            missingId,
            fakePng(),
          ),
          throwsA(isA<NotFoundException>()),
        );
      });

      test('when admin deletes then every version is removed', () async {
        final boss = await admin();
        final food = await seedFood();
        final other = await seedFood('Milk');
        await endpoints.image.createFoodItemImage(
          boss.session,
          food.id!,
          fakePng(),
        );
        await endpoints.image.createFoodItemImage(
          boss.session,
          food.id!,
          fakePng(),
        );
        await endpoints.image.createFoodItemImage(
          boss.session,
          other.id!,
          fakePng(),
        );

        final removed = await endpoints.image.deleteFoodItemImage(
          boss.session,
          food.id!,
        );

        final session = rawSession();
        expect(removed, 2);
        expect(
          await images.latestPath(session, ImagePaths.foodItem(food.id!)),
          isNull,
        );
        expect(
          await images.latestPath(session, ImagePaths.foodItem(other.id!)),
          'FoodItem/${other.id!.uuid}/1',
        );
      });

      test('when there is no image then delete removes nothing', () async {
        final boss = await admin();

        final removed = await endpoints.image.deleteFoodItemImage(
          boss.session,
          missingId,
        );

        expect(removed, 0);
      });

      test(
        'when getting food item image then returns latest data or null',
        () async {
          final boss = await admin();
          final user = await signedInAs(sessionBuilder);
          final food = await seedFood();

          final empty = await endpoints.image.getFoodItemImage(
            user.session,
            food.id!,
          );
          expect(empty, isNull);

          await endpoints.image.createFoodItemImage(
            boss.session,
            food.id!,
            fakePng(64),
          );
          final loaded = await endpoints.image.getFoodItemImage(
            user.session,
            food.id!,
          );
          expect(loaded, isNotNull);
          expect(loaded!.lengthInBytes, 64);
        },
      );
    });

    group('category image', () {
      test('when admin creates and deletes then path uses Category/', () async {
        final boss = await admin();
        final category = await seedCategory();

        final path = await endpoints.image.createCategoryImage(
          boss.session,
          category.id!,
          fakePng(),
        );
        final removed = await endpoints.image.deleteCategoryImage(
          boss.session,
          category.id!,
        );

        expect(path, 'Category/${category.id!.uuid}/1');
        expect(removed, 1);
      });

      test('when category does not exist then not found', () async {
        final boss = await admin();

        await expectLater(
          endpoints.image.createCategoryImage(
            boss.session,
            missingId,
            fakePng(),
          ),
          throwsA(isA<NotFoundException>()),
        );
      });

      test(
        'when getting category image then returns latest data or null',
        () async {
          final boss = await admin();
          final user = await signedInAs(sessionBuilder);
          final category = await seedCategory();

          final empty = await endpoints.image.getCategoryImage(
            user.session,
            category.id!,
          );
          expect(empty, isNull);

          await endpoints.image.createCategoryImage(
            boss.session,
            category.id!,
            fakePng(72),
          );
          final loaded = await endpoints.image.getCategoryImage(
            user.session,
            category.id!,
          );
          expect(loaded, isNotNull);
          expect(loaded!.lengthInBytes, 72);
        },
      );
    });

    group('user avatar', () {
      test(
        'when user creates then path is User/Avatar/<id>/<version>',
        () async {
          rawSession();
          final user = await signedInAs(sessionBuilder);
          final appUser = await AppUserService().getOrCreateByAuthUserId(
            rawSession(),
            user.authUserId,
          );

          final first = await endpoints.image.createUserAvatar(
            user.session,
            fakePng(),
          );
          final second = await endpoints.image.createUserAvatar(
            user.session,
            fakePng(),
          );

          expect(first, 'User/Avatar/${appUser.id}/1');
          expect(second, 'User/Avatar/${appUser.id}/2');
        },
      );

      test(
        'when user edits by delete then create then version restarts',
        () async {
          rawSession();
          final user = await signedInAs(sessionBuilder);
          await endpoints.image.createUserAvatar(user.session, fakePng());

          final removed = await endpoints.image.deleteUserAvatar(user.session);
          final path = await endpoints.image.createUserAvatar(
            user.session,
            fakePng(),
          );

          expect(removed, 1);
          expect(path, endsWith('/1'));
        },
      );

      test('when another user deletes then own avatar is untouched', () async {
        rawSession();
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);
        final alicePath = await endpoints.image.createUserAvatar(
          alice.session,
          fakePng(),
        );

        final removedByBob = await endpoints.image.deleteUserAvatar(
          bob.session,
        );

        expect(removedByBob, 0);
        final prefix = alicePath.substring(0, alicePath.lastIndexOf('/'));
        expect(await images.latestPath(rawSession(), prefix), alicePath);
      });

      test(
        'when getting user avatar then returns latest data or null',
        () async {
          rawSession();
          final user = await signedInAs(sessionBuilder);
          final otherUser = await signedInAs(sessionBuilder);

          // Before upload -> null
          expect(await endpoints.image.getMyAvatar(user.session), isNull);

          // After upload -> returns bytes
          await endpoints.image.createUserAvatar(user.session, fakePng(80));
          final myAvatar = await endpoints.image.getMyAvatar(user.session);
          expect(myAvatar, isNotNull);
          expect(myAvatar!.lengthInBytes, 80);

          final userAppUser = await AppUserService().getOrCreateByAuthUserId(
            rawSession(),
            user.authUserId,
          );
          final viewedByOther = await endpoints.image.getUserAvatar(
            otherUser.session,
            userAppUser.id!,
          );
          expect(viewedByOther, isNotNull);
          expect(viewedByOther!.lengthInBytes, 80);

          // After delete -> null
          await endpoints.image.deleteUserAvatar(user.session);
          expect(await endpoints.image.getMyAvatar(user.session), isNull);
        },
      );
    });

    group('validation', () {
      test('when image is exactly 2MB then it is accepted', () async {
        final boss = await admin();
        final food = await seedFood();

        final path = await endpoints.image.createFoodItemImage(
          boss.session,
          food.id!,
          fakePng(ImageService.maxImageBytes),
        );

        expect(path, endsWith('/1'));
      });

      test('when image is over 2MB then validation error', () async {
        final boss = await admin();
        final food = await seedFood();

        await expectLater(
          endpoints.image.createFoodItemImage(
            boss.session,
            food.id!,
            fakePng(ImageService.maxImageBytes + 1),
          ),
          throwsA(isA<ValidationException>()),
        );
      });

      test(
        'when image is empty or not an image then validation error',
        () async {
          final boss = await admin();
          final food = await seedFood();
          final notImage = ByteData.view(
            Uint8List.fromList(List.filled(64, 1)).buffer,
          );

          await expectLater(
            endpoints.image.createFoodItemImage(
              boss.session,
              food.id!,
              ByteData(0),
            ),
            throwsA(isA<ValidationException>()),
          );
          await expectLater(
            endpoints.image.createFoodItemImage(
              boss.session,
              food.id!,
              notImage,
            ),
            throwsA(isA<ValidationException>()),
          );
        },
      );

      test('when format is JPEG, GIF or WebP then it is accepted', () async {
        final boss = await admin();
        final food = await seedFood();
        ByteData of(List<int> sig) => ByteData.view(
          Uint8List.fromList([...sig, ...List.filled(16, 0)]).buffer,
        );
        final jpeg = of([0xFF, 0xD8, 0xFF, 0xE0]);
        final gif = of([0x47, 0x49, 0x46, 0x38, 0x39, 0x61]);
        final webp = of([
          0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50, //
        ]);

        for (final data in [jpeg, gif, webp]) {
          await endpoints.image.createFoodItemImage(
            boss.session,
            food.id!,
            data,
          );
        }

        final latest = await images.latestPath(
          rawSession(),
          ImagePaths.foodItem(food.id!),
        );
        expect(latest, endsWith('/3'));
      });
    });

    group('version limit', () {
      test(
        'when more than 5 versions are created then only the latest 5 stay',
        () async {
          final boss = await admin();
          final food = await seedFood();
          for (var i = 0; i < 7; i++) {
            await endpoints.image.createFoodItemImage(
              boss.session,
              food.id!,
              fakePng(),
            );
          }

          final session = rawSession();
          final prefix = ImagePaths.foodItem(food.id!);
          Future<bool> exists(int version) => session.storage.fileExists(
            storageId: ImageService.storageId,
            path: '$prefix/$version',
          );
          expect(await exists(1), isFalse);
          expect(await exists(2), isFalse);
          for (final version in [3, 4, 5, 6, 7]) {
            expect(await exists(version), isTrue);
          }
          expect(await images.latestPath(session, prefix), '$prefix/7');

          final next = await endpoints.image.createFoodItemImage(
            boss.session,
            food.id!,
            fakePng(),
          );
          final removed = await endpoints.image.deleteFoodItemImage(
            boss.session,
            food.id!,
          );

          expect(next, '$prefix/8');
          expect(removed, ImageService.maxVersions);
        },
      );

      test(
        'when avatar is edited many times then it keeps 5 versions',
        () async {
          final user = await signedInAs(sessionBuilder);
          for (var i = 0; i < 6; i++) {
            await endpoints.image.createUserAvatar(user.session, fakePng());
          }

          final removed = await endpoints.image.deleteUserAvatar(user.session);

          expect(removed, ImageService.maxVersions);
        },
      );
    });

    group('versions', () {
      test(
        'when versions reach 10 then numeric max wins over string order',
        () async {
          final session = rawSession();
          const prefix = 'FoodItem/version-test';
          for (var i = 0; i < 10; i++) {
            await images.saveNewVersion(
              session,
              prefix: prefix,
              data: fakePng(),
            );
          }

          expect(await images.latestPath(session, prefix), '$prefix/10');
        },
      );

      test(
        'when prefixes share a leading id then they stay isolated',
        () async {
          final session = rawSession();
          await images.saveNewVersion(
            session,
            prefix: 'User/Avatar/1',
            data: fakePng(),
          );
          await images.saveNewVersion(
            session,
            prefix: 'User/Avatar/12',
            data: fakePng(),
          );

          final removed = await images.deleteAll(session, 'User/Avatar/1');

          expect(removed, 1);
          expect(
            await images.latestPath(session, 'User/Avatar/12'),
            'User/Avatar/12/1',
          );
        },
      );
    });

    group('MealRecipe images', () {
      test('lifecycle: create, get, and delete recipe image', () async {
        final session = rawSession();
        final egg = await seedFood('Egg');
        final user = await signedInAs(sessionBuilder);
        final appUser = await AppUserService().getOrCreateByAuthUserId(
          session,
          user.authUserId,
        );
        final recipe = await MealRecipe.db.insertRow(
          session,
          MealRecipe(
            creatorId: appUser.id,
            ingredients: [
              FoodItemInstance(
                foodItem: FoodItem(id: egg.id, name: 'Egg'),
                quantity: 1,
              ),
            ],
            step: [MealRecipeStep(description: 'Cook')],
          ),
        );

        // Upload
        final path = await endpoints.image.createMealRecipeImage(
          user.session,
          recipe.id!,
          fakePng(100),
        );
        expect(path, 'MealRecipe/${recipe.id!.uuid}/1');

        // Get
        final bytes = await endpoints.image.getMealRecipeImage(
          user.session,
          recipe.id!,
        );
        expect(bytes, isNotNull);
        expect(bytes!.lengthInBytes, 100);

        // Delete
        final deleted = await endpoints.image.deleteMealRecipeImage(
          user.session,
          recipe.id!,
        );
        expect(deleted, 1);

        // Get after delete -> null
        expect(
          await endpoints.image.getMealRecipeImage(user.session, recipe.id!),
          isNull,
        );
      });

      test(
        'when non-owner modifies or reads private recipe image then forbidden',
        () async {
          final session = rawSession();
          final egg = await seedFood('Egg');
          final owner = await signedInAs(sessionBuilder);
          final stranger = await signedInAs(sessionBuilder);
          final ownerAppUser = await AppUserService().getOrCreateByAuthUserId(
            session,
            owner.authUserId,
          );
          final recipe = await MealRecipe.db.insertRow(
            session,
            MealRecipe(
              creatorId: ownerAppUser.id,
              isPublic: false,
              ingredients: [
                FoodItemInstance(
                  foodItem: FoodItem(id: egg.id, name: 'Egg'),
                  quantity: 1,
                ),
              ],
              step: [MealRecipeStep(description: 'Cook')],
            ),
          );
          await endpoints.image.createMealRecipeImage(
            owner.session,
            recipe.id!,
            fakePng(64),
          );

          await expectLater(
            endpoints.image.createMealRecipeImage(
              stranger.session,
              recipe.id!,
              fakePng(64),
            ),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.deleteMealRecipeImage(stranger.session, recipe.id!),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.getMealRecipeImage(stranger.session, recipe.id!),
            throwsA(isA<ForbiddenException>()),
          );
        },
      );

      test(
        'when non-owner modifies or reads private recipe image then forbidden',
        () async {
          final session = rawSession();
          final egg = await seedFood('Egg');
          final owner = await signedInAs(sessionBuilder);
          final stranger = await signedInAs(sessionBuilder);
          final ownerAppUser = await AppUserService().getOrCreateByAuthUserId(
            session,
            owner.authUserId,
          );
          final recipe = await MealRecipe.db.insertRow(
            session,
            MealRecipe(
              creatorId: ownerAppUser.id,
              isPublic: false,
              ingredients: [
                FoodItemInstance(
                  foodItem: FoodItem(id: egg.id, name: 'Egg'),
                  quantity: 1,
                ),
              ],
              step: [MealRecipeStep(description: 'Cook')],
            ),
          );
          await endpoints.image.createMealRecipeImage(
            owner.session,
            recipe.id!,
            fakePng(64),
          );

          await expectLater(
            endpoints.image.createMealRecipeImage(
              stranger.session,
              recipe.id!,
              fakePng(64),
            ),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.deleteMealRecipeImage(stranger.session, recipe.id!),
            throwsA(isA<ForbiddenException>()),
          );
          await expectLater(
            endpoints.image.getMealRecipeImage(stranger.session, recipe.id!),
            throwsA(isA<ForbiddenException>()),
          );
        },
      );

      test('when recipe not found then throws NotFoundException', () async {
        final user = await signedInAs(sessionBuilder);
        await expectLater(
          endpoints.image.createMealRecipeImage(
            user.session,
            missingId,
            fakePng(100),
          ),
          throwsA(isA<NotFoundException>()),
        );
      });
    });
  });
}
