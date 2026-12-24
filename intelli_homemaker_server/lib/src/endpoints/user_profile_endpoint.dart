import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Endpoint quản lý thông tin cá nhân của người dùng đã đăng nhập.
///
/// Thừa kế các hàm chuẩn từ [UserProfileEditBaseEndpoint]:
/// - `get(session)`: Lấy thông tin [UserProfileModel] (email, userName, fullName).
/// - `changeUserName(session, userName)`: Đổi tên hiển thị ngắn/nickname.
/// - `changeFullName(session, fullName)`: Đổi họ và tên đầy đủ.
/// - `removeUserImage(session)`: Xóa ảnh đại diện.
/// - `setUserImage(session, image)`: Cập nhật ảnh đại diện dạng bytes.
class UserProfileEndpoint extends UserProfileEditBaseEndpoint {
  @override
  bool get requireLogin => true;

  /// Tạo hồ sơ nếu tài khoản chưa có.
  ///
  /// App gọi [get] từ nhiều nơi cùng lúc, nên một request khác có thể tạo hồ sơ
  /// giữa lúc đọc và lúc ghi. Khi đó dùng luôn hồ sơ đã có.
  Future<void> _ensureProfileExists(
    Session session,
    UuidValue authUserId,
  ) async {
    if (await _hasProfile(session, authUserId)) return;

    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
    final email = account?.email;
    try {
      await userProfiles.createUserProfile(
        session,
        authUserId,
        UserProfileData(
          email: email,
          userName: email != null && email.contains('@')
              ? email.split('@').first
              : null,
        ),
      );
    } on DatabaseException {
      // Unique index trên authUserId: request song song đã tạo trước.
      if (!await _hasProfile(session, authUserId)) rethrow;
    }
  }

  Future<bool> _hasProfile(Session session, UuidValue authUserId) async {
    final profile = await userProfiles.maybeFindUserProfileByUserId(
      session,
      authUserId,
    );
    return profile != null;
  }

  @override
  Future<UserProfileModel> get(final Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    final authUserId = authInfo.authUserId;
    await _ensureProfileExists(session, authUserId);
    return super.get(session);
  }

  @override
  Future<UserProfileModel> changeUserName(
    final Session session,
    final String? userName,
  ) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    await _ensureProfileExists(session, authInfo.authUserId);
    return super.changeUserName(session, userName);
  }

  @override
  Future<UserProfileModel> changeFullName(
    final Session session,
    final String? fullName,
  ) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    await _ensureProfileExists(session, authInfo.authUserId);
    return super.changeFullName(session, fullName);
  }

  /// Tự xóa tài khoản của chính mình.
  Future<void> deleteMe(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }

    try {
      await AuthServices.instance.authUsers.delete(
        session,
        authUserId: authInfo.authUserId,
      );
    } on DatabaseException catch (e) {
      session.log(
        'Không thể xóa tài khoản ${authInfo.authUserId}: $e',
        level: LogLevel.warning,
      );
      throw const ConflictException(
        'Không thể xóa tài khoản do đang là trưởng nhóm gia đình hoặc có dữ liệu liên kết.',
      );
    }
  }
}
