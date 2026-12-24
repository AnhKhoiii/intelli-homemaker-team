import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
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

  withServerpod('Given UserAdminEndpoint', (sessionBuilder, endpoints) {
    Future<SignedInUser> admin() {
      return signedInAs(sessionBuilder, scopes: {Scope.admin});
    }

    test('when unauthenticated or not admin then calls are rejected', () async {
      final user = await signedInAs(sessionBuilder);

      await expectLater(
        endpoints.userAdmin.listUsers(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        endpoints.userAdmin.listUsers(user.session),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('when admin grants/revokes admin role then scopes update', () async {
      final boss = await admin();
      final bob = await signedInAs(sessionBuilder);
      // Kích hoạt tạo bản ghi AppUser cho bob thông qua API có sẵn.
      await endpoints.familyGroup.listMine(bob.session);

      final promoted = await endpoints.userAdmin.setAdminRole(
        boss.session,
        bob.authUserId,
        true,
      );
      expect(promoted.authUser?.scopeNames, contains(Scope.admin.name));

      final demoted = await endpoints.userAdmin.setAdminRole(
        boss.session,
        bob.authUserId,
        false,
      );
      expect(
        demoted.authUser?.scopeNames ?? const <String>[],
        isNot(contains(Scope.admin.name)),
      );
    });

    test('when admin blocks or deletes user then state updates', () async {
      final boss = await admin();
      final bob = await signedInAs(sessionBuilder);
      await endpoints.familyGroup.listMine(bob.session);

      final blocked = await endpoints.userAdmin.setBlocked(
        boss.session,
        bob.authUserId,
        true,
      );
      expect(blocked.authUser?.blocked, isTrue);

      await endpoints.userAdmin.deleteUser(boss.session, bob.authUserId);
      final remaining = await endpoints.userAdmin.listUsers(boss.session);
      expect(remaining.any((u) => u.authUserId == bob.authUserId), isFalse);
    });

    test('when admin modifies or deletes self then validation error', () async {
      final boss = await admin();
      await endpoints.familyGroup.listMine(boss.session);

      await expectLater(
        endpoints.userAdmin.setAdminRole(boss.session, boss.authUserId, false),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        endpoints.userAdmin.setBlocked(boss.session, boss.authUserId, true),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        endpoints.userAdmin.deleteUser(boss.session, boss.authUserId),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
