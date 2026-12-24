import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given FamilyGroupEndpoint', (sessionBuilder, endpoints) {
    // Thêm thành viên trực tiếp qua DB (addMemberByEmail cần EmailAccount).
    Future<void> addMemberDirectly(
      FamilyGroup group,
      SignedInUser user,
    ) async {
      // Gọi một API bất kỳ để AppUser của user được tạo.
      await endpoints.familyGroup.listMine(user.session);
      final session = sessionBuilder.build();
      final appUser = await AppUser.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(user.authUserId),
      );
      await FamilyGroupAppUser.db.insertRow(
        session,
        FamilyGroupAppUser(familyGroupId: group.id!, appUserId: appUser!.id!),
      );
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.familyGroup.listMine(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when creating a group then caller is leader and first member',
      () async {
        final alice = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          '  Nhà mình  ',
        );
        final mine = await endpoints.familyGroup.listMine(alice.session);
        final members = await endpoints.familyGroup.listMembers(
          alice.session,
          group.id!,
        );

        expect(group.name, 'Nhà mình');
        expect(mine.map((g) => g.id), [group.id]);
        expect(members, hasLength(1));
        expect(members.single.appUserId, group.createById);
      },
    );

    test('when name is blank then validation error', () async {
      final alice = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.familyGroup.create(alice.session, '   '),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when caller is not a member then group is hidden', () async {
      final alice = await signedInAs(sessionBuilder);
      final mallory = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');

      await expectLater(
        endpoints.familyGroup.getById(mallory.session, group.id!),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        endpoints.familyGroup.listMembers(mallory.session, group.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test(
      'when member is not leader then leader-only actions are forbidden',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(alice.session, 'A');
        await addMemberDirectly(group, bob);

        await expectLater(
          endpoints.familyGroup.rename(bob.session, group.id!, 'B'),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.familyGroup.addMemberByEmail(
            bob.session,
            group.id!,
            'x@example.com',
          ),
          throwsA(isA<ForbiddenException>()),
        );
        await expectLater(
          endpoints.familyGroup.delete(bob.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test('when leader renames then name is updated', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');

      final renamed = await endpoints.familyGroup.rename(
        alice.session,
        group.id!,
        'Nhà mới',
      );

      expect(renamed.name, 'Nhà mới');
    });

    test('when adding by email then invalid and unknown emails fail', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');

      await expectLater(
        endpoints.familyGroup.addMemberByEmail(
          alice.session,
          group.id!,
          'not-an-email',
        ),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        endpoints.familyGroup.addMemberByEmail(
          alice.session,
          group.id!,
          'nobody@example.com',
        ),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when member leaves then they lose access', () async {
      final alice = await signedInAs(sessionBuilder);
      final bob = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');
      await addMemberDirectly(group, bob);
      final members = await endpoints.familyGroup.listMembers(
        alice.session,
        group.id!,
      );
      final bobAppUserId = members
          .firstWhere((m) => m.appUserId != group.createById)
          .appUserId;

      await endpoints.familyGroup.removeMember(
        bob.session,
        group.id!,
        bobAppUserId,
      );

      await expectLater(
        endpoints.familyGroup.getById(bob.session, group.id!),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('when leader removes self then validation error', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');

      await expectLater(
        endpoints.familyGroup.removeMember(
          alice.session,
          group.id!,
          group.createById,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('when member removes another member then forbidden', () async {
      final alice = await signedInAs(sessionBuilder);
      final bob = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');
      await addMemberDirectly(group, bob);

      await expectLater(
        endpoints.familyGroup.removeMember(
          bob.session,
          group.id!,
          group.createById,
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('when leader deletes group then it no longer exists', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(alice.session, 'A');

      await endpoints.familyGroup.delete(alice.session, group.id!);

      expect(await endpoints.familyGroup.listMine(alice.session), isEmpty);
    });

    test('listMembers resolves displayName from user profile', () async {
      final alice = await signedInAs(sessionBuilder);
      await endpoints.userProfile.changeFullName(
        alice.session,
        'Nguyễn Minh Anh',
      );
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Nhà Minh Anh',
      );

      final members = await endpoints.familyGroup.listMembers(
        alice.session,
        group.id!,
      );
      expect(members, hasLength(1));
      expect(members.single.displayName, 'Nguyễn Minh Anh');
    });
  });
}
