import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_test/serverpod_test.dart';

/// Người dùng đã đăng nhập trong test.
typedef SignedInUser = ({TestSessionBuilder session, UuidValue authUserId});

/// Tạo một [AuthUser] thật (vì `app_user.authUserId` có khóa ngoại) và trả về
/// session builder đã đăng nhập bằng user đó, với các [scopes] cho trước.
Future<SignedInUser> signedInAs(
  TestSessionBuilder builder, {
  Set<Scope> scopes = const {},
}) async {
  final authUser = await AuthUser.db.insertRow(
    builder.build(),
    AuthUser(scopeNames: {}),
  );
  final authUserId = authUser.id!;
  return (
    session: builder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        authUserId.uuid,
        scopes,
      ),
    ),
    authUserId: authUserId,
  );
}
