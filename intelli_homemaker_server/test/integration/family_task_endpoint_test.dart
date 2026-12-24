import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/family_task_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FamilyTaskEndpoint and FamilyTaskService', (
    sessionBuilder,
    endpoints,
  ) {
    final taskService = FamilyTaskService();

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
        endpoints.familyTask.listByFamily(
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
          'Nhà Alice',
        );

        await expectLater(
          endpoints.familyTask.listByFamily(bob.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test('when member lists tasks then returns family tasks', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Hạnh Phúc',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      await taskService.create(
        session,
        FamilyTask(
          name: 'Mua thực phẩm',
          description: 'Mua thịt bò và rau cải',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final tasks = await endpoints.familyTask.listByFamily(
        alice.session,
        group.id!,
      );

      expect(tasks, hasLength(1));
      expect(tasks.first.name, 'Mua thực phẩm');
      expect(tasks.first.familyGroupId, group.id);
    });

    test('when getById then returns task details', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Vui Vẻ',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      final created = await taskService.create(
        session,
        FamilyTask(
          name: 'Rửa bát',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final detail = await endpoints.familyTask.getById(
        alice.session,
        created.id!,
      );

      expect(detail.id, created.id);
      expect(detail.name, 'Rửa bát');
    });

    test('when updating task then updates are persisted', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Thân Yêu',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      final created = await taskService.create(
        session,
        FamilyTask(
          name: 'Dọn nhà',
          description: 'Quét phòng khách',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final updated = await endpoints.familyTask.update(
        alice.session,
        created.copyWith(name: 'Dọn nhà và lau sàn'),
      );

      expect(updated.name, 'Dọn nhà và lau sàn');
    });

    test(
      'when updating task with assignee outside group then validation error',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final stranger = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình A',
        );
        final aliceAppUser = await getAppUser(alice);

        // Stranger gọi một API để có AppUser record
        await endpoints.familyGroup.listMine(stranger.session);
        final strangerAppUser = await getAppUser(stranger);

        final session = sessionBuilder.build();
        final created = await taskService.create(
          session,
          FamilyTask(
            name: 'Nấu cơm',
            items: [],
            familyGroupId: group.id!,
            assignedToId: aliceAppUser.id!,
            createById: aliceAppUser.id!,
          ),
          creatorAppUserId: aliceAppUser.id!,
        );

        await expectLater(
          endpoints.familyTask.update(
            alice.session,
            created.copyWith(assignedToId: strangerAppUser.id),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test('when deleting task then it is removed', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình B',
      );
      final aliceAppUser = await getAppUser(alice);

      final session = sessionBuilder.build();
      final created = await taskService.create(
        session,
        FamilyTask(
          name: 'Gấp quần áo',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
        creatorAppUserId: aliceAppUser.id!,
      );

      final result = await endpoints.familyTask.delete(
        alice.session,
        created.id!,
      );
      expect(result, isTrue);

      await expectLater(
        endpoints.familyTask.getById(alice.session, created.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when creating task with valid data then task is persisted', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Mới',
      );
      final aliceAppUser = await getAppUser(alice);

      final task = await endpoints.familyTask.create(
        alice.session,
        FamilyTask(
          name: 'Đi chợ',
          description: 'Mua thịt và cá',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
        ),
      );

      expect(task.id, isNotNull);
      expect(task.name, 'Đi chợ');
      expect(task.createById, aliceAppUser.id);
    });

    test(
      'when creating task with assignee and dueDate then creates notification',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình Nhắc Việc',
        );
        final aliceAppUser = await getAppUser(alice);
        final dueDate = DateTime.now().add(const Duration(days: 2));

        final task = await endpoints.familyTask.create(
          alice.session,
          FamilyTask(
            name: 'Nấu bữa tối',
            items: [],
            familyGroupId: group.id!,
            assignedToId: aliceAppUser.id!,
            createById: aliceAppUser.id!,
            dueDate: dueDate,
          ),
        );

        expect(task.id, isNotNull);

        final session = sessionBuilder.build();
        final notis = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(aliceAppUser.id!),
        );

        expect(notis, isNotEmpty);
        expect(
          notis.any((n) => n.description == 'Nhắc việc: Nấu bữa tối'),
          isTrue,
        );
      },
    );

    test(
      'when creating task then the server links its own reminder',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình Liên Kết',
        );
        final aliceAppUser = await getAppUser(alice);
        // App cũ gửi một mã ngẫu nhiên không tồn tại; server phải bỏ qua.
        Future<FamilyTask> createTask(DateTime? dueDate) =>
            endpoints.familyTask.create(
              alice.session,
              FamilyTask(
                scheduledNotifyInstanceId: const Uuid().v4obj(),
                name: 'Tưới cây',
                items: [],
                familyGroupId: group.id!,
                assignedToId: aliceAppUser.id!,
                createById: aliceAppUser.id!,
                dueDate: dueDate,
              ),
            );

        final timed = await createTask(
          DateTime.now().add(const Duration(days: 1)),
        );
        final untimed = await createTask(null);

        final reminder = await ScheduledNotifyInstance.db.findById(
          sessionBuilder.build(),
          timed.scheduledNotifyInstanceId!,
        );
        expect(reminder?.description, 'Nhắc việc: Tưới cây');
        expect(untimed.scheduledNotifyInstanceId, isNull);
      },
    );

    test('when creating task without dueDate then no notification', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Không DueDate',
      );
      final aliceAppUser = await getAppUser(alice);

      await endpoints.familyTask.create(
        alice.session,
        FamilyTask(
          name: 'Việc không hạn chót',
          items: [],
          familyGroupId: group.id!,
          assignedToId: aliceAppUser.id!,
          createById: aliceAppUser.id!,
          dueDate: null,
        ),
      );

      final session = sessionBuilder.build();
      final notis = await ScheduledNotifyInstance.db.find(
        session,
        where: (t) => t.targetId.equals(aliceAppUser.id!),
      );

      expect(
        notis.where((n) => n.description == 'Nhắc việc: Việc không hạn chót'),
        isEmpty,
      );
    });

    test(
      'when creating task with assignee outside group then validation error',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final stranger = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình C',
        );
        final aliceAppUser = await getAppUser(alice);

        await endpoints.familyGroup.listMine(stranger.session);
        final strangerAppUser = await getAppUser(stranger);

        await expectLater(
          endpoints.familyTask.create(
            alice.session,
            FamilyTask(
              name: 'Việc lạ',
              items: [],
              familyGroupId: group.id!,
              assignedToId: strangerAppUser.id!,
              createById: aliceAppUser.id!,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test('when non-member creates task then forbidden', () async {
      final alice = await signedInAs(sessionBuilder);
      final bob = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình D',
      );

      await expectLater(
        endpoints.familyTask.create(
          bob.session,
          FamilyTask(
            name: 'Hack việc',
            items: [],
            familyGroupId: group.id!,
            assignedToId: 999999,
            createById: 999999,
          ),
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test(
      'personal tasks are hidden from other members and blocked on get/update/delete',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình E',
        );
        await endpoints.familyGroup.listMine(bob.session);
        final aliceAppUser = await getAppUser(alice);
        final bobAppUser = await getAppUser(bob);

        final session = sessionBuilder.build();
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(
            familyGroupId: group.id!,
            appUserId: bobAppUser.id!,
          ),
        );

        final personal = await endpoints.familyTask.create(
          alice.session,
          FamilyTask(
            name: 'Mua quà riêng',
            description: '[PERSONAL] ',
            items: [],
            familyGroupId: group.id!,
            // Kể cả client gửi assignedToId là bob, server phải gán về alice
            assignedToId: bobAppUser.id!,
            createById: aliceAppUser.id!,
          ),
        );
        expect(personal.assignedToId, aliceAppUser.id);

        final shared = await endpoints.familyTask.create(
          alice.session,
          FamilyTask(
            name: 'Quét nhà',
            items: [],
            familyGroupId: group.id!,
            assignedToId: bobAppUser.id!,
            createById: aliceAppUser.id!,
          ),
        );

        final aliceList = await endpoints.familyTask.listByFamily(
          alice.session,
          group.id!,
        );
        expect(
          aliceList.map((t) => t.id),
          containsAll([personal.id, shared.id]),
        );

        final bobList = await endpoints.familyTask.listByFamily(
          bob.session,
          group.id!,
        );
        expect(bobList.map((t) => t.id), contains(shared.id));
        expect(bobList.map((t) => t.id), isNot(contains(personal.id)));

        await expectLater(
          endpoints.familyTask.getById(bob.session, personal.id!),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.familyTask.update(
            bob.session,
            personal.copyWith(name: 'Đổi lén'),
          ),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.familyTask.delete(bob.session, personal.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    // Nhóm test "trước khi sửa" của spec 0006: chỉ đi qua endpoint, nên giữ
    // nguyên hành vi (loại lỗi và thứ tự ưu tiên) khi cấu trúc bên trong đổi.
    group('error order and personal rules (spec 0006)', () {
      final unknownId = UuidValue.fromString(
        '00000000-0000-4000-8000-000000000001',
      );

      // AppUser được tạo lười ở lần đầu gọi API, nên gọi một API trước.
      Future<AppUser> appUserOf(SignedInUser user) async {
        await endpoints.familyGroup.listMine(user.session);
        return getAppUser(user);
      }

      Future<void> addMember(
        UuidValue groupId,
        AppUser appUser,
      ) async {
        await FamilyGroupAppUser.db.insertRow(
          sessionBuilder.build(),
          FamilyGroupAppUser(familyGroupId: groupId, appUserId: appUser.id!),
        );
      }

      Future<({SignedInUser alice, AppUser aliceUser, FamilyGroup group})>
      aliceWithGroup(String name) async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(alice.session, name);
        return (
          alice: alice,
          aliceUser: await appUserOf(alice),
          group: group,
        );
      }

      FamilyTask draft(
        UuidValue groupId,
        int userId, {
        String name = 'Việc mẫu',
        String? description,
        DateTime? dueDate,
      }) => FamilyTask(
        name: name,
        description: description,
        items: [],
        familyGroupId: groupId,
        assignedToId: userId,
        createById: userId,
        dueDate: dueDate,
      );

      test('outsider gets Forbidden on getById, update and delete', () async {
        final ctx = await aliceWithGroup('Nhà Quyền');
        final bob = await signedInAs(sessionBuilder);
        final task = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(ctx.group.id!, ctx.aliceUser.id!),
        );

        await expectLater(
          endpoints.familyTask.getById(bob.session, task.id!),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.familyTask.update(
            bob.session,
            task.copyWith(name: 'Đổi'),
          ),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.familyTask.delete(bob.session, task.id!),
          throwsA(isA<ForbiddenException>()),
        );
      });

      test(
        'missing task gets NotFound on getById, update and delete',
        () async {
          final ctx = await aliceWithGroup('Nhà Không Có');
          final message = 'Công việc không tồn tại.';

          await expectLater(
            endpoints.familyTask.getById(ctx.alice.session, unknownId),
            throwsA(
              isA<NotFoundException>().having(
                (e) => e.message,
                'message',
                message,
              ),
            ),
          );
          await expectLater(
            endpoints.familyTask.update(
              ctx.alice.session,
              draft(ctx.group.id!, ctx.aliceUser.id!).copyWith(id: unknownId),
            ),
            throwsA(isA<NotFoundException>()),
          );
          await expectLater(
            endpoints.familyTask.delete(ctx.alice.session, unknownId),
            throwsA(isA<NotFoundException>()),
          );
        },
      );

      test('update without id gets ValidationException', () async {
        final ctx = await aliceWithGroup('Nhà Thiếu Mã');

        await expectLater(
          endpoints.familyTask.update(
            ctx.alice.session,
            draft(ctx.group.id!, ctx.aliceUser.id!),
          ),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              'ID công việc không được để trống.',
            ),
          ),
        );
      });

      test('outsider creating a task with empty name gets Forbidden', () async {
        final ctx = await aliceWithGroup('Nhà Ngoại Lệ');
        final bob = await signedInAs(sessionBuilder);
        final bobUser = await appUserOf(bob);

        await expectLater(
          endpoints.familyTask.create(
            bob.session,
            draft(ctx.group.id!, bobUser.id!, name: '   '),
          ),
          throwsA(isA<ForbiddenException>()),
        );
      });

      test(
        'member editing another personal task and assigning an outsider gets Forbidden',
        () async {
          final ctx = await aliceWithGroup('Nhà Việc Riêng');
          final bob = await signedInAs(sessionBuilder);
          final bobUser = await appUserOf(bob);
          final carol = await signedInAs(sessionBuilder);
          final carolUser = await appUserOf(carol);
          await addMember(ctx.group.id!, bobUser);
          final personal = await endpoints.familyTask.create(
            ctx.alice.session,
            draft(
              ctx.group.id!,
              ctx.aliceUser.id!,
              description: '[PERSONAL] quà',
            ),
          );

          await expectLater(
            endpoints.familyTask.update(
              bob.session,
              personal.copyWith(
                description: 'công khai',
                assignedToId: carolUser.id!,
              ),
            ),
            throwsA(isA<ForbiddenException>()),
          );
        },
      );

      test(
        'assignee outside the group on update gets ValidationException',
        () async {
          final ctx = await aliceWithGroup('Nhà Giao Việc');
          final carol = await signedInAs(sessionBuilder);
          final carolUser = await appUserOf(carol);
          final task = await endpoints.familyTask.create(
            ctx.alice.session,
            draft(ctx.group.id!, ctx.aliceUser.id!),
          );

          await expectLater(
            endpoints.familyTask.update(
              ctx.alice.session,
              task.copyWith(assignedToId: carolUser.id!),
            ),
            throwsA(
              isA<ValidationException>().having(
                (e) => e.message,
                'message',
                'Người được giao việc phải là thành viên trong nhóm gia đình.',
              ),
            ),
          );
        },
      );

      test('turning a family task personal assigns it to the caller', () async {
        final ctx = await aliceWithGroup('Nhà Chuyển Riêng');
        final bob = await signedInAs(sessionBuilder);
        final bobUser = await appUserOf(bob);
        await addMember(ctx.group.id!, bobUser);
        final task = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(ctx.group.id!, bobUser.id!),
        );
        expect(task.assignedToId, bobUser.id);

        final updated = await endpoints.familyTask.update(
          ctx.alice.session,
          task.copyWith(description: '[PERSONAL] riêng'),
        );

        expect(updated.assignedToId, ctx.aliceUser.id);
      });

      Future<List<ScheduledNotifyInstance>> remindersOf(int appUserId) =>
          ScheduledNotifyInstance.db.find(
            sessionBuilder.build(),
            where: (t) => t.targetId.equals(appUserId),
          );

      test('editing dueDate replaces the old reminder', () async {
        final ctx = await aliceWithGroup('Nhà Hạn Chót');
        final created = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(
            ctx.group.id!,
            ctx.aliceUser.id!,
            dueDate: DateTime.now().add(const Duration(days: 2)),
          ),
        );
        expect(created.scheduledNotifyInstanceId, isNotNull);
        final newDue = DateTime.now().add(const Duration(days: 5)).toUtc();

        final updated = await endpoints.familyTask.update(
          ctx.alice.session,
          created.copyWith(dueDate: newDue),
        );

        final reminders = await remindersOf(ctx.aliceUser.id!);
        expect(reminders, hasLength(1));
        expect(updated.scheduledNotifyInstanceId, reminders.single.id);
        expect(
          reminders.single.scheduledAt!.difference(newDue).inSeconds.abs(),
          lessThan(1),
        );
      });

      test('clearing dueDate removes the reminder', () async {
        final ctx = await aliceWithGroup('Nhà Bỏ Hạn');
        final created = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(
            ctx.group.id!,
            ctx.aliceUser.id!,
            dueDate: DateTime.now().add(const Duration(days: 2)),
          ),
        );

        final updated = await endpoints.familyTask.update(
          ctx.alice.session,
          created.copyWith(dueDate: null),
        );

        expect(updated.scheduledNotifyInstanceId, isNull);
        expect(updated.dueDate, isNull);
        expect(await remindersOf(ctx.aliceUser.id!), isEmpty);
      });

      test(
        'reassigning the task moves the reminder to the new assignee',
        () async {
          final ctx = await aliceWithGroup('Nhà Đổi Người');
          final bob = await signedInAs(sessionBuilder);
          final bobUser = await appUserOf(bob);
          await addMember(ctx.group.id!, bobUser);
          final created = await endpoints.familyTask.create(
            ctx.alice.session,
            draft(
              ctx.group.id!,
              ctx.aliceUser.id!,
              dueDate: DateTime.now().add(const Duration(days: 2)),
            ),
          );

          await endpoints.familyTask.update(
            ctx.alice.session,
            created.copyWith(assignedToId: bobUser.id!),
          );

          expect(await remindersOf(ctx.aliceUser.id!), isEmpty);
          expect(await remindersOf(bobUser.id!), hasLength(1));
        },
      );

      test('deleting the task removes its reminder', () async {
        final ctx = await aliceWithGroup('Nhà Xóa Việc');
        final created = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(
            ctx.group.id!,
            ctx.aliceUser.id!,
            dueDate: DateTime.now().add(const Duration(days: 2)),
          ),
        );

        await endpoints.familyTask.delete(ctx.alice.session, created.id!);

        expect(await remindersOf(ctx.aliceUser.id!), isEmpty);
      });

      test('task without dueDate is saved without a dueDate', () async {
        final ctx = await aliceWithGroup('Nhà Không Hạn');
        final created = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(ctx.group.id!, ctx.aliceUser.id!),
        );

        expect(created.dueDate, isNull);
        final stored = await endpoints.familyTask.getById(
          ctx.alice.session,
          created.id!,
        );
        expect(stored.dueDate, isNull);
      });

      test('quantity and unit survive a reload', () async {
        final ctx = await aliceWithGroup('Nhà Số Lượng');
        final created = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(
            ctx.group.id!,
            ctx.aliceUser.id!,
          ).copyWith(quantity: 2.5, unitName: ' kg '),
        );

        final stored = await endpoints.familyTask.getById(
          ctx.alice.session,
          created.id!,
        );
        expect(stored.quantity, 2.5);
        expect(stored.unitName, 'kg');
      });

      test('non positive quantity is rejected', () async {
        final ctx = await aliceWithGroup('Nhà Số Lượng Sai');
        await expectLater(
          endpoints.familyTask.create(
            ctx.alice.session,
            draft(ctx.group.id!, ctx.aliceUser.id!).copyWith(quantity: 0),
          ),
          throwsA(isA<ValidationException>()),
        );
      });

      test('non creator cannot turn a family task personal', () async {
        final ctx = await aliceWithGroup('Nhà Chuyển Riêng Sai');
        final bob = await signedInAs(sessionBuilder);
        final bobUser = await appUserOf(bob);
        await addMember(ctx.group.id!, bobUser);
        final task = await endpoints.familyTask.create(
          ctx.alice.session,
          draft(ctx.group.id!, bobUser.id!),
        );

        await expectLater(
          endpoints.familyTask.update(
            bob.session,
            task.copyWith(description: '[PERSONAL] riêng'),
          ),
          throwsA(isA<ForbiddenException>()),
        );
        final stored = await endpoints.familyTask.getById(
          bob.session,
          task.id!,
        );
        expect(stored.description, isNot(contains('[PERSONAL]')));
      });
    });
  });
}
