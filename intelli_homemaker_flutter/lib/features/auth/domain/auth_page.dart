enum AuthPage { signIn, register, reset }

/// Dữ liệu người dùng nhập trên form đăng nhập, đăng ký hoặc đặt lại mật khẩu.
class AuthFormInput {
  const AuthFormInput({
    this.email = '',
    this.password = '',
    this.code = '',
    this.fullName = '',
    this.userName = '',
  });

  final String email;
  final String password;
  final String code;
  final String fullName;
  final String userName;
}

String? validateAuthEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Vui lòng nhập email.';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Email chưa đúng định dạng.';
  }
  return null;
}

String? validateNewPassword(String? value) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu.';
  if (value.length < 8) return 'Mật khẩu cần có ít nhất 8 ký tự.';
  if (value.trim() != value) {
    return 'Mật khẩu không được có khoảng trắng ở đầu hoặc cuối.';
  }
  return null;
}

String? validateRequiredPassword(String? value) =>
    value == null || value.isEmpty ? 'Vui lòng nhập mật khẩu.' : null;

String? validateVerificationCode(String? value) =>
    value == null || value.trim().isEmpty ? 'Vui lòng nhập mã xác minh.' : null;
