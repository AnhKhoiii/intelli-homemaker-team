import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Thông tin hiển thị cơ bản của người dùng được tổng hợp từ Auth Profile và Email.
class ResolvedUserInfo {
  const ResolvedUserInfo({
    this.displayName,
    this.userName,
    this.email,
  });

  final String? displayName;
  final String? userName;
  final String? email;
}

/// Helper tra cứu hàng loạt thông tin hồ sơ người dùng theo `appUserId`.
class UserProfileLookupHelper {
  /// Chọn tên hiển thị ưu tiên `fullName` -> `userName` -> phần trước `@` của email.
  static String? bestDisplayName(UserProfile? profile, String? fallbackEmail) {
    final full = profile?.fullName?.trim();
    if (full != null && full.isNotEmpty) return full;
    final user = profile?.userName?.trim();
    if (user != null && user.isNotEmpty) return user;
    final email = (profile?.email ?? fallbackEmail)?.trim();
    if (email != null && email.isNotEmpty) {
      return email.contains('@') ? email.split('@').first : email;
    }
    return null;
  }

  /// Trả về Map `<appUserId, ResolvedUserInfo>` cho tập [appUserIds].
  static Future<Map<int, ResolvedUserInfo>> resolveByAppUserIds(
    Session session,
    Iterable<int> appUserIds,
  ) async {
    final ids = appUserIds.toSet();
    if (ids.isEmpty) return const {};

    final appUsers = await AppUser.db.find(
      session,
      where: (t) => t.id.inSet(ids),
    );
    if (appUsers.isEmpty) return const {};

    final authUserIdByAppId = <int, UuidValue>{
      for (final u in appUsers)
        if (u.id != null) u.id!: u.authUserId,
    };
    final authIds = authUserIdByAppId.values.toSet();
    if (authIds.isEmpty) return const {};

    final profiles = await UserProfile.db.find(
      session,
      where: (t) => t.authUserId.inSet(authIds),
    );
    final profileByAuth = <UuidValue, UserProfile>{
      for (final p in profiles) p.authUserId: p,
    };

    final accounts = await EmailAccount.db.find(
      session,
      where: (t) => t.authUserId.inSet(authIds),
    );
    final emailByAuth = <UuidValue, String>{
      for (final a in accounts) a.authUserId: a.email,
    };

    final result = <int, ResolvedUserInfo>{};
    for (final entry in authUserIdByAppId.entries) {
      final profile = profileByAuth[entry.value];
      final email = profile?.email ?? emailByAuth[entry.value];
      result[entry.key] = ResolvedUserInfo(
        displayName: bestDisplayName(profile, email),
        userName: profile?.userName,
        email: email,
      );
    }
    return result;
  }
}
