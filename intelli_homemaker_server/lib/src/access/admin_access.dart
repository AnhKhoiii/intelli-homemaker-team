import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Kiểm tra người gọi có quyền quản trị hay không, dùng cho endpoint phục vụ cả
/// người dùng thường. Endpoint chỉ dành cho admin thì dùng `requiredScopes`.
class AdminAccess {
  const AdminAccess();

  bool isAdmin(Session session) =>
      session.authenticated?.scopes.contains(Scope.admin) ?? false;

  /// Ném [ForbiddenException] nếu người gọi không phải admin.
  void requireAdmin(Session session) {
    if (!isAdmin(session)) {
      throw const ForbiddenException('Chỉ quản trị viên mới có quyền này.');
    }
  }
}
