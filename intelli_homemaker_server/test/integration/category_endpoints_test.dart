import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'support/storage_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Category endpoints', (sessionBuilder, endpoints) {
    final missingId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000000',
    );

    Future<SignedInUser> admin() {
      return signedInAs(sessionBuilder, scopes: {Scope.admin});
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.category.search(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        endpoints.categoryAdmin.create(sessionBuilder, 'Rau củ'),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('when user is not admin then write calls are rejected', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.categoryAdmin.create(user.session, 'Rau củ'),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
      await expectLater(
        endpoints.categoryAdmin.delete(user.session, missingId),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('when admin creates then category is saved and searchable', () async {
      final boss = await admin();
      final user = await signedInAs(sessionBuilder);

      final created = await endpoints.categoryAdmin.create(
        boss.session,
        '  Đồ uống  ',
        description: '  Nước giải khát  ',
      );
      final found = await endpoints.category.search(
        user.session,
        query: 'do uong',
      );

      expect(created.name, 'Đồ uống');
      expect(created.description, 'Nước giải khát');
      expect(found.map((c) => c.id), [created.id]);
    });

    test('when name duplicates ignoring diacritics then conflict', () async {
      final boss = await admin();
      await endpoints.categoryAdmin.create(boss.session, 'Thịt tươi');

      await expectLater(
        endpoints.categoryAdmin.create(boss.session, 'THIT TUOI'),
        throwsA(isA<ConflictException>()),
      );
    });

    test(
      'when admin updates and deletes category then state updates',
      () async {
        final boss = await admin();
        final cat = await endpoints.categoryAdmin.create(
          boss.session,
          'Gia vị',
        );

        final updated = await endpoints.categoryAdmin.update(
          boss.session,
          cat.id!,
          'Gia vị khô',
          description: 'Tiêu, ớt, tỏi',
        );
        expect(updated.name, 'Gia vị khô');
        expect(updated.description, 'Tiêu, ớt, tỏi');

        await endpoints.categoryAdmin.delete(boss.session, cat.id!);
        await expectLater(
          endpoints.category.getById(boss.session, cat.id!),
          throwsA(isA<NotFoundException>()),
        );
      },
    );

    test('when assigning and removing food items then links update', () async {
      final boss = await admin();
      final user = await signedInAs(sessionBuilder);
      final cat = await endpoints.categoryAdmin.create(boss.session, 'Hải sản');
      final session = sessionBuilder.build();
      final shrimp = await FoodItem.db.insertRow(
        session,
        FoodItem(name: 'Tôm sú'),
      );

      await endpoints.categoryAdmin.assignFoodItem(
        boss.session,
        cat.id!,
        shrimp.id!,
      );

      final foods = await endpoints.category.listFoodItems(
        user.session,
        cat.id!,
      );
      final cats = await endpoints.category.listCategoriesForFoodItem(
        user.session,
        shrimp.id!,
      );
      expect(foods.map((f) => f.id), [shrimp.id]);
      expect(cats.map((c) => c.id), [cat.id]);

      await endpoints.categoryAdmin.removeFoodItem(
        boss.session,
        cat.id!,
        shrimp.id!,
      );
      expect(
        await endpoints.category.listFoodItems(user.session, cat.id!),
        isEmpty,
      );
    });

    test(
      'when admin deletes category then all its images are removed',
      () async {
        final boss = await admin();
        final cat = await endpoints.categoryAdmin.create(
          boss.session,
          'Gia vị',
        );
        final session = sessionBuilder.build();
        ensureDataCloudStorage(session);
        for (var i = 0; i < 2; i++) {
          await endpoints.image.createCategoryImage(
            boss.session,
            cat.id!,
            fakePng(),
          );
        }

        await endpoints.categoryAdmin.delete(boss.session, cat.id!);

        expect(
          await ImageService().latestPath(
            session,
            ImagePaths.category(cat.id!),
          ),
          isNull,
        );
      },
    );

    test('when delete is a conflict then images are kept', () async {
      final boss = await admin();
      final cat = await endpoints.categoryAdmin.create(boss.session, 'Hải sản');
      final session = sessionBuilder.build();
      ensureDataCloudStorage(session);
      final shrimp = await FoodItem.db.insertRow(
        session,
        FoodItem(name: 'Tôm sú'),
      );
      await endpoints.categoryAdmin.assignFoodItem(
        boss.session,
        cat.id!,
        shrimp.id!,
      );
      await endpoints.image.createCategoryImage(
        boss.session,
        cat.id!,
        fakePng(),
      );

      await expectLater(
        endpoints.categoryAdmin.delete(boss.session, cat.id!),
        throwsA(isA<ConflictException>()),
      );

      expect(
        await ImageService().latestPath(session, ImagePaths.category(cat.id!)),
        isNotNull,
      );
    });
  });
}
