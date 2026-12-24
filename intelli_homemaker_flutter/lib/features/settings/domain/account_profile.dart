/// Thông tin tài khoản đăng nhập của người dùng hiện tại.
class AccountProfile {
  const AccountProfile({this.fullName, this.userName, this.email});

  final String? fullName;
  final String? userName;
  final String? email;
}
