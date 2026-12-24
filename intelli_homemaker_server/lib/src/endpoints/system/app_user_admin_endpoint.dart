import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API quản trị tài khoản người dùng hệ thống.
/// Chỉ người dùng [Scope.admin] mới gọi được.
class UserAdminEndpoint extends Endpoint {
  final AppUserService _appUsers = AppUserService();

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  /// Lấy danh sách tài khoản
  Future<List<AppUser>> listUsers(
    Session session, {
    int? limit,
    int? offset,
  }) {
    return _appUsers.listAll(session, limit: limit, offset: offset);
  }

  /// Tìm tài khoản theo email đăng nhập
  Future<AppUser?> findByEmail(Session session, String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      throw const ValidationException('Email không được để trống.');
    }
    final user = await _appUsers.getOrCreateByEmail(session, cleanEmail);
    if (user?.id == null) return null;
    return _appUsers.getByIdWithAuth(session, user!.id!);
  }

  /// Lấy email theo [authUserId].
  Future<String?> getEmail(Session session, UuidValue authUserId) {
    return _appUsers.getEmailByAuthUserId(session, authUserId);
  }

  /// Cấp / gỡ quyền Admin
  Future<AppUser> setAdminRole(
    Session session,
    UuidValue authUserId,
    bool isAdmin,
  ) {
    return _appUsers.setAdminRole(
      session,
      targetAuthUserId: authUserId,
      isAdmin: isAdmin,
      currentAdminAuthUserId: _currentAuthUserId(session),
    );
  }

  /// Khóa / mở khóa tài khoản.
  Future<AppUser> setBlocked(
    Session session,
    UuidValue authUserId,
    bool blocked,
  ) {
    return _appUsers.setBlocked(
      session,
      targetAuthUserId: authUserId,
      blocked: blocked,
      currentAdminAuthUserId: _currentAuthUserId(session),
    );
  }

  /// Xóa tài khoản
  Future<void> deleteUser(Session session, UuidValue authUserId) {
    return _appUsers.deleteUser(
      session,
      targetAuthUserId: authUserId,
      currentAdminAuthUserId: _currentAuthUserId(session),
    );
  }

  UuidValue _currentAuthUserId(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw const ForbiddenException('Cần đăng nhập.');
    }
    return authUserId;
  }
}
