import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FamilyAccess', (sessionBuilder, endpoints) {
    final access = FamilyAccess();

    test('when session is not signed in then requireCaller is Forbidden', () {
      expect(
        access.requireCaller(sessionBuilder.build()),
        throwsA(
          isA<ForbiddenException>().having(
            (e) => e.message,
            'message',
            'Yêu cầu đăng nhập.',
          ),
        ),
      );
    });

    test('when signed in then requireCaller returns the AppUser', () async {
      final alice = await signedInAs(sessionBuilder);

      final caller = await access.requireCaller(alice.session.build());

      expect(caller.authUserId, alice.authUserId);
      expect(caller.id, isNotNull);
    });

    test(
      'when member then requireMember passes, outsider is blocked',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Quyền Truy Cập',
        );
        final aliceUser = await access.requireCaller(alice.session.build());
        final bobUser = await access.requireCaller(bob.session.build());
        final session = sessionBuilder.build();

        await access.requireMember(session, group.id!, aliceUser.id!);
        await expectLater(
          access.requireMember(session, group.id!, bobUser.id!),
          throwsA(
            isA<ForbiddenException>().having(
              (e) => e.message,
              'message',
              'Bạn không phải là thành viên của nhóm gia đình này.',
            ),
          ),
        );
      },
    );

    test(
      'when group is missing or caller is outsider then requireGroupMember '
      'is NotFound with the same message',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Kín',
        );
        final aliceUser = await access.requireCaller(alice.session.build());
        final bobUser = await access.requireCaller(bob.session.build());
        final session = sessionBuilder.build();

        final found = await access.requireGroupMember(
          session,
          group.id!,
          aliceUser.id!,
        );
        expect(found.id, group.id);

        final notFound = throwsA(
          isA<NotFoundException>().having(
            (e) => e.message,
            'message',
            'Nhóm không tồn tại.',
          ),
        );
        await expectLater(
          access.requireGroupMember(session, group.id!, bobUser.id!),
          notFound,
        );
        await expectLater(
          access.requireGroupMember(
            session,
            UuidValue.fromString(
              '00000000-0000-4000-8000-000000000000',
            ),
            aliceUser.id!,
          ),
          notFound,
        );
      },
    );

    test(
      'when member is not the leader then requireLeader is Forbidden',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Trưởng Nhóm',
        );
        final aliceUser = await access.requireCaller(alice.session.build());
        final bobUser = await access.requireCaller(bob.session.build());
        final session = sessionBuilder.build();
        await FamilyGroupService().addMember(session, group.id!, bobUser.id!);

        final leaderGroup = await access.requireLeader(
          session,
          group.id!,
          aliceUser.id!,
        );
        expect(leaderGroup.id, group.id);
        await expectLater(
          access.requireLeader(session, group.id!, bobUser.id!),
          throwsA(
            isA<ForbiddenException>().having(
              (e) => e.message,
              'message',
              'Chỉ trưởng nhóm mới có quyền này.',
            ),
          ),
        );
      },
    );
  });
}
