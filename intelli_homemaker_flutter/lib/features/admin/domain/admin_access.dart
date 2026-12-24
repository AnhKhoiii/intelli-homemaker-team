/// Tài khoản có quyền quản trị khi có một trong hai scope này.
bool hasAdminScope(Iterable<String>? scopes) {
  if (scopes == null) return false;
  return scopes.contains('serverpod.admin') || scopes.contains('admin');
}
