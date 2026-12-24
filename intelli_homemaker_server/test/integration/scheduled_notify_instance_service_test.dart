import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/scheduled_notify_instance_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given ScheduledNotifyInstanceService', (
    sessionBuilder,
    endpoints,
  ) {
    final service = ScheduledNotifyInstanceService();
    final appUserService = AppUserService();

    Future<AppUser> createTestAppUser() async {
      final signedIn = await signedInAs(sessionBuilder);
      final session = sessionBuilder.build();
      return appUserService.getOrCreateByAuthUserId(
        session,
        signedIn.authUserId,
      );
    }

    test(
      'when creating with valid data then returns inserted instance',
      () async {
        final session = sessionBuilder.build();
        final user = await createTestAppUser();
        final scheduleTime = DateTime.now().add(const Duration(hours: 2));

        final created = await service.create(
          session,
          ScheduledNotifyInstance(
            description: 'Nhắc việc gia đình',
            targetId: user.id!,
            scheduledAt: scheduleTime,
          ),
        );

        expect(created.id, isNotNull);
        expect(created.description, 'Nhắc việc gia đình');
        expect(created.targetId, user.id);
      },
    );

    test('when scheduledAt is null then throws ValidationException', () async {
      final session = sessionBuilder.build();
      final user = await createTestAppUser();

      await expectLater(
        service.create(
          session,
          ScheduledNotifyInstance(
            description: 'Test null scheduledAt',
            targetId: user.id!,
            scheduledAt: null,
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test(
      'when description exceeds max length then throws ValidationException',
      () async {
        final session = sessionBuilder.build();
        final user = await createTestAppUser();

        await expectLater(
          service.create(
            session,
            ScheduledNotifyInstance(
              description: 'a' * 501,
              targetId: user.id!,
              scheduledAt: DateTime.now(),
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test('when creating batch then inserts all instances', () async {
      final session = sessionBuilder.build();
      final user1 = await createTestAppUser();
      final user2 = await createTestAppUser();
      final scheduleTime = DateTime.now().add(const Duration(days: 1));

      final instances = [
        ScheduledNotifyInstance(
          description: 'Hết hạn sữa',
          targetId: user1.id!,
          scheduledAt: scheduleTime,
        ),
        ScheduledNotifyInstance(
          description: 'Hết hạn sữa',
          targetId: user2.id!,
          scheduledAt: scheduleTime,
        ),
      ];

      final createdBatch = await service.createBatch(session, instances);
      expect(createdBatch, hasLength(2));
      expect(createdBatch.every((i) => i.id != null), isTrue);
    });

    test(
      'when listing for target then returns only that user notifications',
      () async {
        final session = sessionBuilder.build();
        final user1 = await createTestAppUser();
        final user2 = await createTestAppUser();

        await service.create(
          session,
          ScheduledNotifyInstance(
            description: 'Noti for user 1',
            targetId: user1.id!,
            scheduledAt: DateTime.now().add(const Duration(hours: 1)),
          ),
        );
        await service.create(
          session,
          ScheduledNotifyInstance(
            description: 'Noti for user 2',
            targetId: user2.id!,
            scheduledAt: DateTime.now().add(const Duration(hours: 1)),
          ),
        );

        final listUser1 = await service.listForTarget(session, user1.id!);
        expect(listUser1, hasLength(1));
        expect(listUser1.first.description, 'Noti for user 1');
        expect(listUser1.first.targetId, user1.id);
      },
    );

    test('when getById then returns instance or null', () async {
      final session = sessionBuilder.build();
      final user = await createTestAppUser();

      final created = await service.create(
        session,
        ScheduledNotifyInstance(
          description: 'Single query',
          targetId: user.id!,
          scheduledAt: DateTime.now(),
        ),
      );

      final found = await service.getById(session, created.id!);
      expect(found, isNotNull);
      expect(found!.id, created.id);

      final notFound = await service.getById(
        session,
        UuidValue.fromString('00000000-0000-4000-8000-000000000000'),
      );
      expect(notFound, isNull);
    });

    test('when deleting existing then removes from DB', () async {
      final session = sessionBuilder.build();
      final user = await createTestAppUser();

      final created = await service.create(
        session,
        ScheduledNotifyInstance(
          description: 'To delete',
          targetId: user.id!,
          scheduledAt: DateTime.now(),
        ),
      );

      final deleted = await service.delete(session, created.id!);
      expect(deleted, isTrue);

      final found = await service.getById(session, created.id!);
      expect(found, isNull);
    });

    test('when deleting non-existent then throws NotFoundException', () async {
      final session = sessionBuilder.build();

      await expectLater(
        service.delete(
          session,
          UuidValue.fromString('00000000-0000-4000-8000-000000000000'),
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
