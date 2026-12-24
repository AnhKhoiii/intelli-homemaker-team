import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'support/storage_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FoodItemAdminEndpoint', (sessionBuilder, endpoints) {
    final missingId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000000',
    );

    Future<SignedInUser> admin() {
      return signedInAs(sessionBuilder, scopes: {Scope.admin});
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.foodItemAdmin.create(sessionBuilder, 'Egg'),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('when user is not admin then calls are rejected', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.foodItemAdmin.create(user.session, 'Egg'),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
      await expectLater(
        endpoints.foodItemAdmin.delete(user.session, missingId),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('when admin creates then food is saved and readable', () async {
      final boss = await admin();

      final created = await endpoints.foodItemAdmin.create(
        boss.session,
        '  Thịt bò  ',
        description: '  Thịt bò tươi  ',
      );
      final fetched = await endpoints.foodItem.getById(
        boss.session,
        created.id!,
      );

      expect(created.id, isNotNull);
      expect(fetched.name, 'Thịt bò');
      expect(fetched.description, 'Thịt bò tươi');
    });

    test('when name is blank or too long then validation error', () async {
      final boss = await admin();

      await expectLater(
        endpoints.foodItemAdmin.create(boss.session, '   '),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        endpoints.foodItemAdmin.create(boss.session, 'x' * 201),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        endpoints.foodItemAdmin.create(
          boss.session,
          'Egg',
          description: 'x' * 1001,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test(
      'when name duplicates ignoring case and diacritics then conflict',
      () async {
        final boss = await admin();
        await endpoints.foodItemAdmin.create(boss.session, 'Thịt bò');

        await expectLater(
          endpoints.foodItemAdmin.create(boss.session, 'THIT BO'),
          throwsA(isA<ConflictException>()),
        );
      },
    );

    test('when admin updates then name and description change', () async {
      final boss = await admin();
      final food = await endpoints.foodItemAdmin.create(boss.session, 'Egg');

      final updated = await endpoints.foodItemAdmin.update(
        boss.session,
        food.id!,
        'Duck egg',
        description: 'Trứng vịt',
      );

      expect(updated.id, food.id);
      expect(updated.name, 'Duck egg');
      expect(updated.description, 'Trứng vịt');
    });

    test('when updating with its own name then it is allowed', () async {
      final boss = await admin();
      final food = await endpoints.foodItemAdmin.create(boss.session, 'Egg');

      final updated = await endpoints.foodItemAdmin.update(
        boss.session,
        food.id!,
        'egg',
      );

      expect(updated.name, 'egg');
    });

    test('when updating to another food name then conflict', () async {
      final boss = await admin();
      await endpoints.foodItemAdmin.create(boss.session, 'Egg');
      final other = await endpoints.foodItemAdmin.create(boss.session, 'Milk');

      await expectLater(
        endpoints.foodItemAdmin.update(boss.session, other.id!, 'EGG'),
        throwsA(isA<ConflictException>()),
      );
    });

    test('when updating or deleting a missing food then not found', () async {
      final boss = await admin();

      await expectLater(
        endpoints.foodItemAdmin.update(boss.session, missingId, 'Egg'),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        endpoints.foodItemAdmin.delete(boss.session, missingId),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when admin deletes then food is gone', () async {
      final boss = await admin();
      final food = await endpoints.foodItemAdmin.create(boss.session, 'Egg');

      await endpoints.foodItemAdmin.delete(boss.session, food.id!);

      await expectLater(
        endpoints.foodItem.getById(boss.session, food.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test(
      'when food is referenced by a category then delete is a conflict',
      () async {
        final boss = await admin();
        final food = await endpoints.foodItemAdmin.create(boss.session, 'Egg');
        final session = sessionBuilder.build();
        final category = await Category.db.insertRow(
          session,
          Category(name: 'Protein'),
        );
        await CategoryFoodItem.db.insertRow(
          session,
          CategoryFoodItem(categoryId: category.id!, foodItemId: food.id!),
        );

        await expectLater(
          endpoints.foodItemAdmin.delete(boss.session, food.id!),
          throwsA(isA<ConflictException>()),
        );
      },
    );

    test('when admin deletes food then all its images are removed', () async {
      final boss = await admin();
      final food = await endpoints.foodItemAdmin.create(boss.session, 'Egg');
      final session = sessionBuilder.build();
      ensureDataCloudStorage(session);
      for (var i = 0; i < 2; i++) {
        await endpoints.image.createFoodItemImage(
          boss.session,
          food.id!,
          fakePng(),
        );
      }

      await endpoints.foodItemAdmin.delete(boss.session, food.id!);

      expect(
        await ImageService().latestPath(session, ImagePaths.foodItem(food.id!)),
        isNull,
      );
    });

    test('when delete is a conflict then images are kept', () async {
      final boss = await admin();
      final food = await endpoints.foodItemAdmin.create(boss.session, 'Egg');
      final session = sessionBuilder.build();
      ensureDataCloudStorage(session);
      final category = await Category.db.insertRow(
        session,
        Category(name: 'Protein'),
      );
      await CategoryFoodItem.db.insertRow(
        session,
        CategoryFoodItem(categoryId: category.id!, foodItemId: food.id!),
      );
      await endpoints.image.createFoodItemImage(
        boss.session,
        food.id!,
        fakePng(),
      );

      await expectLater(
        endpoints.foodItemAdmin.delete(boss.session, food.id!),
        throwsA(isA<ConflictException>()),
      );

      expect(
        await ImageService().latestPath(session, ImagePaths.foodItem(food.id!)),
        isNotNull,
      );
    });
  });
}
