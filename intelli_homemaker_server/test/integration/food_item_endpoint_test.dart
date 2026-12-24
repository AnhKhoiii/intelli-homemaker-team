import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FoodItemEndpoint', (sessionBuilder, endpoints) {
    Future<void> seed(List<String> names) async {
      final session = sessionBuilder.build();
      for (final name in names) {
        await FoodItem.db.insertRow(session, FoodItem(name: name));
      }
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.foodItem.search(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('when searching by name then match ignores case', () async {
      await seed(['Beef', 'Chicken breast', 'Pork']);
      final user = await signedInAs(sessionBuilder);

      final result = await endpoints.foodItem.search(
        user.session,
        query: 'bEEf',
      );

      expect(result.map((f) => f.name), ['Beef']);
    });

    test(
      'when query has special characters then they match literally',
      () async {
        await seed(['Beef', 'Pork 100%']);
        final user = await signedInAs(sessionBuilder);

        final result = await endpoints.foodItem.search(
          user.session,
          query: '%',
        );

        expect(result.map((f) => f.name), ['Pork 100%']);
      },
    );

    test(
      'when query has no diacritics then Vietnamese names still match',
      () async {
        await seed(['Thịt bò', 'Cá hồi', 'Rau muống', 'Đậu phụ']);
        final user = await signedInAs(sessionBuilder);

        Future<List<String>> find(String q) async =>
            (await endpoints.foodItem.search(
              user.session,
              query: q,
            )).map((f) => f.name).toList();

        expect(await find('thit bo'), ['Thịt bò']);
        expect(await find('CA'), ['Cá hồi']);
        expect(await find('dau'), ['Đậu phụ']);
        expect(await find('Rau Muống'), ['Rau muống']);
      },
    );

    test('when query has diacritics then they match too', () async {
      await seed(['Thịt bò', 'Thịt gà']);
      final user = await signedInAs(sessionBuilder);

      final result = await endpoints.foodItem.search(
        user.session,
        query: 'gà',
      );

      expect(result.map((f) => f.name), ['Thịt gà']);
    });

    test(
      'when searching then paging applies to the filtered results',
      () async {
        await seed(['Thịt bò', 'Thịt gà', 'Thịt heo', 'Cá hồi']);
        final user = await signedInAs(sessionBuilder);

        final page = await endpoints.foodItem.search(
          user.session,
          query: 'thit',
          limit: 2,
          offset: 1,
        );

        expect(page.map((f) => f.name), ['Thịt gà', 'Thịt heo']);
      },
    );

    test('when no query then results are sorted by name and paged', () async {
      await seed(['C', 'A', 'B']);
      final user = await signedInAs(sessionBuilder);

      final page = await endpoints.foodItem.search(
        user.session,
        limit: 2,
        offset: 1,
      );

      expect(page.map((f) => f.name), ['B', 'C']);
    });

    test('when limit is out of range then it is clamped', () async {
      await seed(['A', 'B']);
      final user = await signedInAs(sessionBuilder);

      final result = await endpoints.foodItem.search(user.session, limit: -5);

      expect(result, hasLength(1));
    });

    test('when query is too long then validation error', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.foodItem.search(user.session, query: 'x' * 101),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when id exists then it is returned, otherwise not found', () async {
      final session = sessionBuilder.build();
      final food = await FoodItem.db.insertRow(session, FoodItem(name: 'Egg'));
      final user = await signedInAs(sessionBuilder);

      final found = await endpoints.foodItem.getById(user.session, food.id!);

      expect(found.name, 'Egg');
      await expectLater(
        endpoints.foodItem.getById(
          user.session,
          UuidValue.fromString('00000000-0000-4000-8000-000000000000'),
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
