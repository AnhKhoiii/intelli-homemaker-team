import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FridgeItemEndpoint', (sessionBuilder, endpoints) {
    Future<FoodItem> seedFood(String name) {
      final session = sessionBuilder.build();
      return FoodItem.db.insertRow(session, FoodItem(name: name));
    }

    Future<MeasuringUnit> seedUnit(String name) async {
      final session = sessionBuilder.build();
      final id = const Uuid().v7obj();
      return MeasuringUnit.db.insertRow(
        session,
        MeasuringUnit(id: id, name: name, baseUnitId: id, scaleFactor: 1),
      );
    }

    Future<AppUser> getAppUser(SignedInUser user) async {
      final session = sessionBuilder.build();
      final appUser = await AppUser.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(user.authUserId),
      );
      return appUser!;
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.fridgeItem.listByFamily(
          sessionBuilder,
          UuidValue.fromString('00000000-0000-4000-8000-000000000000'),
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when caller is not a member of the group then access is forbidden',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Alice Tủ Lạnh',
        );

        await expectLater(
          endpoints.fridgeItem.listByFamily(bob.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test(
      'when creating fridge item with expiry then creates notifications for all current members',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Hai Người',
        );
        final aliceAppUser = await getAppUser(alice);

        // Bob cần một AppUser
        await endpoints.familyGroup.listMine(bob.session);
        final bobAppUser = await getAppUser(bob);

        // Đảm bảo Bob là thành viên
        final session = sessionBuilder.build();
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(
            familyGroupId: group.id!,
            appUserId: bobAppUser.id!,
          ),
        );

        final milk = await seedFood('Sữa tươi');
        final bottle = await seedUnit('Hộp');
        final expiry = DateTime.now().add(const Duration(days: 7));

        final item = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: milk.id!,
            quantity: 2.0,
            measuringUnitId: bottle.id!,
            expiry: expiry,
          ),
        );

        expect(item.id, isNotNull);
        expect(item.quantity, 2.0);

        // Kiểm tra thông báo được tạo cho cả Alice và Bob
        final notisAlice = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        final notisBob = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(bobAppUser.id!),
        );

        expect(
          notisAlice.any(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
          ),
          isTrue,
        );
        final aliceNoti = notisAlice.firstWhere(
          (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
        );
        // Kiểm tra thời điểm nhắc được lập trước 3 ngày
        final diff = expiry.difference(aliceNoti.scheduledAt!).inDays;
        expect(diff, 3);
        expect(
          notisBob.any(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
          ),
          isTrue,
        );

        // Kiểm tra thành viên vào sau KHÔNG nhận thông báo
        final charlie = await signedInAs(sessionBuilder);
        await endpoints.familyGroup.listMine(charlie.session);
        final charlieAppUser = await getAppUser(charlie);
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(
            familyGroupId: group.id!,
            appUserId: charlieAppUser.id!,
          ),
        );

        final notisCharlie = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(charlieAppUser.id!),
        );
        expect(
          notisCharlie.where(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa tươi',
          ),
          isEmpty,
        );
      },
    );

    test(
      'when creating without expiry then no notifications created',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Không Hạn',
        );
        final aliceAppUser = await getAppUser(alice);
        final salt = await seedFood('Muối');
        final gram = await seedUnit('Gói');

        final item = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: salt.id!,
            quantity: 1.0,
            measuringUnitId: gram.id!,
            expiry: null,
          ),
        );

        expect(item.id, isNotNull);

        final session = sessionBuilder.build();
        final notis = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        expect(
          notis.where((n) => n.description!.contains('Muối')),
          isEmpty,
        );
      },
    );

    test(
      'when creating with non-existent foodItemId then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Lỗi Thực Phẩm',
        );
        final bottle = await seedUnit('Chai');
        final fakeFoodId = UuidValue.fromString(
          '00000000-0000-4000-8000-000000000000',
        );

        await expectLater(
          endpoints.fridgeItem.create(
            alice.session,
            FridgeItem(
              familyId: group.id!,
              foodItemId: fakeFoodId,
              quantity: 1.0,
              measuringUnitId: bottle.id!,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when creating with non-existent measuringUnitId then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Lỗi Đơn Vị',
        );
        final apple = await seedFood('Táo');
        final fakeUnitId = UuidValue.fromString(
          '00000000-0000-4000-8000-000000000000',
        );

        await expectLater(
          endpoints.fridgeItem.create(
            alice.session,
            FridgeItem(
              familyId: group.id!,
              foodItemId: apple.id!,
              quantity: 1.0,
              measuringUnitId: fakeUnitId,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when creating with quantity <= 0 then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Số Lượng Sai',
        );
        final orange = await seedFood('Cam');
        final kg = await seedUnit('Kg');

        await expectLater(
          endpoints.fridgeItem.create(
            alice.session,
            FridgeItem(
              familyId: group.id!,
              foodItemId: orange.id!,
              quantity: 0.0,
              measuringUnitId: kg.id!,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when listing family fridge items then returns with relations',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Danh Sách',
        );
        final beef = await seedFood('Thịt bò');
        final gram = await seedUnit('Gram');

        await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: beef.id!,
            quantity: 500.0,
            measuringUnitId: gram.id!,
          ),
        );

        final list = await endpoints.fridgeItem.listByFamily(
          alice.session,
          group.id!,
        );

        expect(list, hasLength(1));
        expect(list.first.foodItem?.name, 'Thịt bò');
        expect(list.first.measuringUnit?.name, 'Gram');
      },
    );

    test('when getById then returns item details', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Xem Chi Tiết',
      );
      final pork = await seedFood('Thịt heo');
      final kg = await seedUnit('Kg');

      final created = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: pork.id!,
          quantity: 1.5,
          measuringUnitId: kg.id!,
        ),
      );

      final found = await endpoints.fridgeItem.getById(
        alice.session,
        created.id!,
      );
      expect(found.id, created.id);
      expect(found.quantity, 1.5);
    });

    test('when updating fridge item then updates are persisted', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Sửa Đổi',
      );
      final bread = await seedFood('Bánh mì');
      final piece = await seedUnit('Chiếc');

      final created = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: bread.id!,
          quantity: 3.0,
          measuringUnitId: piece.id!,
        ),
      );

      final updated = await endpoints.fridgeItem.update(
        alice.session,
        created.copyWith(quantity: 5.0),
      );
      expect(updated.quantity, 5.0);

      final refetched = await endpoints.fridgeItem.getById(
        alice.session,
        created.id!,
      );
      expect(refetched.quantity, 5.0);
    });

    test('when deleting fridge item then removed from DB', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Xóa',
      );
      final cheese = await seedFood('Phô mai');
      final box = await seedUnit('Hộp');

      final created = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: cheese.id!,
          quantity: 1.0,
          measuringUnitId: box.id!,
        ),
      );

      final deleted = await endpoints.fridgeItem.delete(
        alice.session,
        created.id!,
      );
      expect(deleted, isTrue);

      await expectLater(
        endpoints.fridgeItem.getById(alice.session, created.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test(
      'when updating expiry or deleting fridge item then syncs scheduled notifications',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Đồng Bộ Nhắc Hạn',
        );
        final aliceAppUser = await getAppUser(alice);
        final yogurt = await seedFood('Sữa chua');
        final box = await seedUnit('Hũ');
        final expiry1 = DateTime.now().add(const Duration(days: 10));

        final created = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group.id!,
            foodItemId: yogurt.id!,
            quantity: 4.0,
            measuringUnitId: box.id!,
            expiry: expiry1,
          ),
        );

        final session = sessionBuilder.build();
        var notis = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        expect(
          notis.where(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa chua',
          ),
          hasLength(1),
        );

        // Cập nhật ngày hết hạn mới
        final expiry2 = DateTime.now().add(const Duration(days: 20));
        await endpoints.fridgeItem.update(
          alice.session,
          created.copyWith(expiry: expiry2),
        );

        notis = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        final updatedNotis = notis
            .where((n) => n.description == 'Thực phẩm sắp hết hạn: Sữa chua')
            .toList();
        expect(updatedNotis, hasLength(1));
        final diff = expiry2.difference(updatedNotis.first.scheduledAt!).inDays;
        expect(diff, 3);

        // Xóa thực phẩm -> thông báo được dọn sạch
        await endpoints.fridgeItem.delete(alice.session, created.id!);
        notis = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );
        expect(
          notis.where(
            (n) => n.description == 'Thực phẩm sắp hết hạn: Sữa chua',
          ),
          isEmpty,
        );
      },
    );

    test(
      'deleting or updating one item keeps notifications of other items with same name',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group1 = await endpoints.familyGroup.create(alice.session, 'G1');
        final group2 = await endpoints.familyGroup.create(alice.session, 'G2');
        final aliceAppUser = await getAppUser(alice);
        final milk = await seedFood('Sữa cùng tên');
        final carton = await seedUnit('Hộp');

        final expiryA = DateTime.now().add(const Duration(days: 10));
        final expiryB = DateTime.now().add(const Duration(days: 20));

        final itemA1 = await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group1.id!,
            foodItemId: milk.id!,
            quantity: 1.0,
            measuringUnitId: carton.id!,
            expiry: expiryA,
          ),
        );
        await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group1.id!,
            foodItemId: milk.id!,
            quantity: 2.0,
            measuringUnitId: carton.id!,
            expiry: expiryB,
          ),
        );
        final session = sessionBuilder.build();
        Future<List<ScheduledNotifyInstance>> reminders() =>
            ScheduledNotifyInstance.db.find(
              session,
              where: (t) =>
                  t.targetId.equals(aliceAppUser.id!) &
                  t.description.equals('Thực phẩm sắp hết hạn: Sữa cùng tên'),
            );
        final beforeGroup2 = (await reminders()).map((n) => n.id).toSet();
        await endpoints.fridgeItem.create(
          alice.session,
          FridgeItem(
            familyId: group2.id!,
            foodItemId: milk.id!,
            quantity: 1.0,
            measuringUnitId: carton.id!,
            expiry: expiryA,
          ),
        );
        final group2Reminder = (await reminders()).singleWhere(
          (n) => !beforeGroup2.contains(n.id),
        );

        await endpoints.fridgeItem.delete(alice.session, itemA1.id!);

        final remaining = await reminders();
        // Còn nguyên 1 nhắc hạn của group1 (expiryB) và 1 nhắc hạn của group2 (expiryA)
        expect(remaining, hasLength(2));
        expect(remaining.map((n) => n.id), contains(group2Reminder.id));
      },
    );

    test('deleting an already expired item removes its reminder', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Expired',
      );
      final user = await getAppUser(alice);
      final food = await seedFood('Expired milk');
      final unit = await seedUnit('Carton');
      final item = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: food.id!,
          quantity: 1,
          measuringUnitId: unit.id!,
          expiry: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      await endpoints.fridgeItem.delete(alice.session, item.id!);
      final reminders = await ScheduledNotifyInstance.db.find(
        sessionBuilder.build(),
        where: (t) =>
            t.targetId.equals(user.id!) &
            t.description.equals('Thực phẩm sắp hết hạn: Expired milk'),
      );
      expect(reminders, isEmpty);
    });

    Future<(SignedInUser, FridgeItem, int)> seedItem(DateTime expiry) async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Hạn',
      );
      final food = await seedFood('Sữa chua');
      final unit = await seedUnit('Hũ');
      final item = await endpoints.fridgeItem.create(
        alice.session,
        FridgeItem(
          familyId: group.id!,
          foodItemId: food.id!,
          quantity: 1,
          measuringUnitId: unit.id!,
          expiry: expiry,
        ),
      );
      return (alice, item, (await getAppUser(alice)).id!);
    }

    Future<List<ScheduledNotifyInstance>> remindersOf(int appUserId) =>
        ScheduledNotifyInstance.db.find(
          sessionBuilder.build(),
          where: (t) => t.targetId.equals(appUserId),
        );

    test('when creating then expiry is rounded to Vietnam midnight', () async {
      // 00:00 trên máy UTC-5.
      final (_, item, userId) = await seedItem(DateTime.utc(2099, 12, 5, 5));

      expect(item.expiry, DateTime.utc(2099, 12, 4, 17));
      expect(
        (await remindersOf(userId)).single.scheduledAt,
        DateTime.utc(2099, 12, 1, 17),
      );
    });

    test('when updating within the same day then reminders are kept', () async {
      final (alice, item, userId) = await seedItem(
        DateTime.utc(2099, 12, 5, 5),
      );
      // Dòng tạo trước spec 0005: hạn chưa làm tròn.
      await FridgeItem.db.updateRow(
        sessionBuilder.build(),
        item.copyWith(expiry: DateTime.utc(2099, 12, 5, 8)),
      );
      final before = (await remindersOf(userId)).single;
      await ScheduledNotifyInstance.db.updateRow(
        sessionBuilder.build(),
        before.copyWith(scheduledAt: DateTime.utc(2099, 11, 1)),
      );

      final updated = await endpoints.fridgeItem.update(
        alice.session,
        item.copyWith(quantity: 2, expiry: DateTime.utc(2099, 12, 4, 17)),
      );

      expect(updated.expiry, DateTime.utc(2099, 12, 4, 17));
      final after = (await remindersOf(userId)).single;
      expect(after.id, before.id);
      expect(after.scheduledAt, DateTime.utc(2099, 11, 1));
    });

    test('when updating to another day then reminders move', () async {
      final (alice, item, userId) = await seedItem(
        DateTime.utc(2099, 12, 5, 5),
      );

      await endpoints.fridgeItem.update(
        alice.session,
        item.copyWith(expiry: DateTime.utc(2099, 12, 9, 17)),
      );

      expect(
        (await remindersOf(userId)).single.scheduledAt,
        DateTime.utc(2099, 12, 6, 17),
      );
    });
  });
}
