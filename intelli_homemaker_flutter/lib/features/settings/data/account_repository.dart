import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../domain/account_profile.dart';

/// Hồ sơ và vòng đời tài khoản của người đang đăng nhập.
abstract interface class AccountRepository {
  Future<AccountProfile> getProfile();
  Future<void> changeFullName(String? fullName);
  Future<void> changeUserName(String? userName);
  Future<void> deleteAccount();
}

class ServerpodAccountRepository implements AccountRepository {
  ServerpodAccountRepository({required this.client});

  final Client client;

  @override
  Future<AccountProfile> getProfile() async {
    final profile = await client.userProfile.get();
    return AccountProfile(
      fullName: profile.fullName,
      userName: profile.userName,
      email: profile.email,
    );
  }

  @override
  Future<void> changeFullName(String? fullName) =>
      client.userProfile.changeFullName(fullName);

  @override
  Future<void> changeUserName(String? userName) =>
      client.userProfile.changeUserName(userName);

  @override
  Future<void> deleteAccount() => client.userProfile.deleteMe();
}

/// Bản dùng khi chưa kết nối server: hồ sơ trống, không sửa hay xóa được.
class MockAccountRepository implements AccountRepository {
  MockAccountRepository({this.profile = const AccountProfile()});

  AccountProfile profile;

  @override
  Future<AccountProfile> getProfile() async => profile;

  @override
  Future<void> changeFullName(String? fullName) async {
    profile = AccountProfile(
      fullName: fullName,
      userName: profile.userName,
      email: profile.email,
    );
  }

  @override
  Future<void> changeUserName(String? userName) async {
    profile = AccountProfile(
      fullName: profile.fullName,
      userName: userName,
      email: profile.email,
    );
  }

  @override
  Future<void> deleteAccount() async {}
}
