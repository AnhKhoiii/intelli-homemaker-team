import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Lưới an toàn của mục 13: mỗi lần đổi số lượng qua `FridgeItemEndpoint` phải
/// ghi đúng giao dịch thống kê, và `FridgeStatsEndpoint` kiểm quyền như cũ.
void main() {
  withServerpod('Given fridge stock and stats endpoints', (
    sessionBuilder,
    endpoints,
  ) {
    Future<({FoodItem food, MeasuringUnit unit})> seed(String name) async {
      final session = sessionBuilder.build();
      final food = await FoodItem.db.insertRow(session, FoodItem(name: name));
      final id = const Uuid().v7obj();
      final unit = await MeasuringUnit.db.insertRow(
        session,
        MeasuringUnit(id: id, name: 'Hộp', baseUnitId: id, scaleFactor: 1),
      );
      return (food: food, unit: unit);
    }

    Future<List<double>> changes(UuidValue familyId) async {
      final rows = await FridgeTransaction.db.find(
        sessionBuilder.build(),
        where: (t) => t.familyId.equals(familyId),
        orderBy: (t) => t.createdAt,
      );
      return [for (final row in rows) row.quantityChange];
    }

    test(
      'when quantity changes then each change logs its transaction',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà A',
        );
        final s = await seed('Sữa');

        final item = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: s.food.id!,
            quantity: 5,
            measuringUnitId: s.unit.id!,
          ),
        );
        expect(await changes(group.id!), [5]);

        await endpoints.fridgeItem.update(
          alice.session,
          item.copyWith(quantity: 3),
        );
        expect(await changes(group.id!), [5, -2]);

        // Đổi sang thực phẩm khác: trừ hết dòng cũ, cộng dòng mới.
        final other = await seed('Trứng');
        await endpoints.fridgeItem.update(
          alice.session,
          item.copyWith(foodItemId: other.food.id!, quantity: 4),
        );
        expect(await changes(group.id!), [5, -2, -3, 4]);

        await endpoints.fridgeItem.delete(alice.session, item.id!);
        expect(await changes(group.id!), [5, -2, -3, 4, -4]);
      },
    );

    test('when update targets a missing id then not found', () async {
      final alice = await signedInAs(sessionBuilder);
      final s = await seed('Cá');
      await expectLater(
        endpoints.fridgeItem.update(
          alice.session,
          FridgeItem(
            id: const Uuid().v7obj(),
            familyId: const Uuid().v7obj(),
            foodItemId: s.food.id!,
            quantity: 1,
            measuringUnitId: s.unit.id!,
          ),
        ),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when update has no id then validation error', () async {
      final alice = await signedInAs(sessionBuilder);
      final s = await seed('Thịt');
      await expectLater(
        endpoints.fridgeItem.update(
          alice.session,
          FridgeItem(
            familyId: const Uuid().v7obj(),
            foodItemId: s.food.id!,
            quantity: 1,
            measuringUnitId: s.unit.id!,
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when stats caller is not a member then forbidden', () async {
      final alice = await signedInAs(sessionBuilder);
      final bob = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'Nhà B');

      await expectLater(
        endpoints.fridgeStats.getMonthlyStats(
          bob.session,
          group.id!,
          year: 2026,
          month: 12,
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('when stats month is invalid then validation error', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'Nhà C');

      await expectLater(
        endpoints.fridgeStats.getMonthlyStats(
          alice.session,
          group.id!,
          year: 2026,
          month: 13,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when stock was added this month then stats report it', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'Nhà D');
      final s = await seed('Gạo');
      await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: s.food.id!,
          quantity: 2,
          measuringUnitId: s.unit.id!,
        ),
      );

      final now = DateTime.now();
      final stats = await endpoints.fridgeStats.getMonthlyStats(
        alice.session,
        group.id!,
        year: now.year,
        month: now.month,
      );
      expect(stats.single.totalAdded, 2);
      expect(stats.single.closingQuantity, 2);
    });
  });
}
