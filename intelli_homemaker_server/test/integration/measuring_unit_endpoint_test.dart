import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given MeasuringUnit endpoints', (sessionBuilder, endpoints) {
    final missingId = UuidValue.fromString(
      '00000000-0000-4000-8000-000000000000',
    );

    Future<SignedInUser> admin() {
      return signedInAs(sessionBuilder, scopes: {Scope.admin});
    }

    Future<MeasuringUnit> seedBaseUnit(String name) async {
      final session = sessionBuilder.build();
      final id = const Uuid().v7obj();
      return MeasuringUnit.db.insertRow(
        session,
        MeasuringUnit(id: id, name: name, baseUnitId: id, scaleFactor: 1),
      );
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.measuringUnit.list(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        endpoints.measuringUnitAdmin.delete(sessionBuilder, missingId),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('when user is not admin then write calls are rejected', () async {
      final user = await signedInAs(sessionBuilder);
      final gram = await seedBaseUnit('gram');

      await expectLater(
        endpoints.measuringUnitAdmin.create(
          user.session,
          'kilogram',
          baseUnitId: gram.id!,
          scaleFactor: 1000,
        ),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('when admin manages measuring units then CRUD works', () async {
      final boss = await admin();
      final user = await signedInAs(sessionBuilder);
      final gram = await seedBaseUnit('gram');

      final kg = await endpoints.measuringUnitAdmin.create(
        boss.session,
        'kilogram',
        baseUnitId: gram.id!,
        scaleFactor: 1000,
      );

      final list = await endpoints.measuringUnit.list(
        user.session,
        query: 'kilo',
      );
      expect(list.map((u) => u.id), [kg.id]);
      expect(list.single.scaleFactor, 1000);

      final updated = await endpoints.measuringUnitAdmin.update(
        boss.session,
        kg.id!,
        'kg',
        baseUnitId: gram.id!,
        scaleFactor: 1000,
      );
      expect(updated.name, 'kg');

      await endpoints.measuringUnitAdmin.delete(boss.session, kg.id!);
      await expectLater(
        endpoints.measuringUnit.getById(user.session, kg.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test(
      'when admin omits baseUnitId then creates self-referenced base unit',
      () async {
        final boss = await admin();
        final created = await endpoints.measuringUnitAdmin.create(
          boss.session,
          'phần',
        );
        expect(created.id, isNotNull);
        expect(created.baseUnitId, equals(created.id));
        expect(created.scaleFactor, equals(1));
      },
    );
  });
}
