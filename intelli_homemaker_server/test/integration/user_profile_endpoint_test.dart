import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  setUpAll(() {
    AuthServices.set(
      tokenManagerBuilders: [
        JwtConfigFromPasswords(),
      ],
      identityProviderBuilders: [
        ServerpodCloudEmailIdpConfig(
          appDisplayName: 'intelli_homemaker',
        ),
      ],
    );
  });

  withServerpod('Given UserProfileEndpoint', (sessionBuilder, endpoints) {
    test(
      'when calling get without login then throws ForbiddenException or rejected',
      () async {
        expect(
          () => endpoints.userProfile.get(sessionBuilder),
          throwsA(isA<Exception>()),
        );
      },
    );

    test('when calling get as signed-in user then returns profile', () async {
      final user = await signedInAs(sessionBuilder);

      final profile = await endpoints.userProfile.get(user.session);
      expect(profile, isNotNull);
      expect(profile.authUserId, equals(user.authUserId));
    });

    test('when changing userName then profile updates', () async {
      final user = await signedInAs(sessionBuilder);

      final updated = await endpoints.userProfile.changeUserName(
        user.session,
        'haidang2026',
      );
      expect(updated.userName, equals('haidang2026'));

      final fetched = await endpoints.userProfile.get(user.session);
      expect(fetched.userName, equals('haidang2026'));
    });

    test('when changing fullName then profile updates', () async {
      final user = await signedInAs(sessionBuilder);

      final updated = await endpoints.userProfile.changeFullName(
        user.session,
        'Nguyễn Hải Đăng',
      );
      expect(updated.fullName, equals('Nguyễn Hải Đăng'));

      final fetched = await endpoints.userProfile.get(user.session);
      expect(fetched.fullName, equals('Nguyễn Hải Đăng'));
    });

    test('when calling deleteMe then authUser is deleted', () async {
      final user = await signedInAs(sessionBuilder);

      await endpoints.userProfile.deleteMe(user.session);

      final session = sessionBuilder.build();
      final exists = await AuthUser.db.findById(session, user.authUserId);
      expect(exists, isNull);
    });
  });

  withServerpod(
    'Given UserProfileEndpoint with parallel calls',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test(
        'when a new user calls get several times at once then all succeed',
        () async {
          final user = await signedInAs(sessionBuilder);
          addTearDown(
            () => AuthUser.db.deleteWhere(
              sessionBuilder.build(),
              where: (t) => t.id.equals(user.authUserId),
            ),
          );

          final profiles = await Future.wait([
            for (var i = 0; i < 5; i++) endpoints.userProfile.get(user.session),
          ]);

          expect(
            profiles.map((p) => p.authUserId),
            everyElement(user.authUserId),
          );
          expect(
            await UserProfile.db.count(
              sessionBuilder.build(),
              where: (t) => t.authUserId.equals(user.authUserId),
            ),
            1,
          );
        },
      );
    },
  );
}
