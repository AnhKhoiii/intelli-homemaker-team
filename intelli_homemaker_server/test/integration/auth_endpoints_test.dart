import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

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

  withServerpod(
    'Auth Endpoints Integration Tests',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('emailIdp hasAccount returns false when not logged in', () async {
        final hasAcc = await endpoints.emailIdp.hasAccount(sessionBuilder);
        expect(hasAcc, isFalse);
      });

      test(
        'emailIdp login with invalid credentials throws EmailAccountLoginException',
        () async {
          expect(
            () async => await endpoints.emailIdp.login(
              sessionBuilder,
              email: 'unknown@example.com',
              password: 'WrongPassword123!',
            ),
            throwsA(isA<EmailAccountLoginException>()),
          );
        },
      );

      test(
        'jwtRefresh refreshAccessToken without token throws Exception',
        () async {
          expect(
            () async =>
                await endpoints.jwtRefresh.refreshAccessToken(sessionBuilder),
            throwsA(isA<Exception>()),
          );
        },
      );
    },
  );
}
