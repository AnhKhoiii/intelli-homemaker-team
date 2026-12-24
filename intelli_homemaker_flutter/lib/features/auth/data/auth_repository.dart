import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// Các bước đăng ký và đặt lại mật khẩu bằng email. Đăng nhập và đăng xuất
/// nằm ở `AuthClient` trong `client.dart`.
abstract interface class AuthRepository {
  Future<UuidValue> startRegistration({required String email});
  Future<String> verifyRegistrationCode({
    required UuidValue requestId,
    required String code,
  });

  /// Tạo tài khoản và đăng nhập luôn.
  Future<void> finishRegistration({
    required String token,
    required String password,
  });

  /// Lưu họ tên và tên hiển thị sau khi đăng ký. Chuỗi rỗng thì bỏ qua.
  Future<void> saveNames({required String fullName, required String userName});

  Future<UuidValue> startPasswordReset({required String email});
  Future<String> verifyPasswordResetCode({
    required UuidValue requestId,
    required String code,
  });
  Future<void> finishPasswordReset({
    required String token,
    required String newPassword,
  });
}

class ServerpodAuthRepository implements AuthRepository {
  /// [clientProvider] đọc `client` lúc gọi, vì màn đăng nhập có thể được tạo
  /// trước khi client khởi tạo xong (nút "Thử lại").
  ServerpodAuthRepository({required this.clientProvider});

  final Client Function() clientProvider;

  Client get _client => clientProvider();

  @override
  Future<UuidValue> startRegistration({required String email}) =>
      _client.emailIdp.startRegistration(email: email);

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue requestId,
    required String code,
  }) => _client.emailIdp.verifyRegistrationCode(
    accountRequestId: requestId,
    verificationCode: code,
  );

  @override
  Future<void> finishRegistration({
    required String token,
    required String password,
  }) async {
    final authSuccess = await _client.emailIdp.finishRegistration(
      registrationToken: token,
      password: password,
    );
    await _client.auth.updateSignedInUser(authSuccess);
  }

  @override
  Future<void> saveNames({
    required String fullName,
    required String userName,
  }) async {
    if (fullName.isNotEmpty) {
      await _client.userProfile.changeFullName(fullName);
    }
    if (userName.isNotEmpty) {
      await _client.userProfile.changeUserName(userName);
    }
  }

  @override
  Future<UuidValue> startPasswordReset({required String email}) =>
      _client.emailIdp.startPasswordReset(email: email);

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue requestId,
    required String code,
  }) => _client.emailIdp.verifyPasswordResetCode(
    passwordResetRequestId: requestId,
    verificationCode: code,
  );

  @override
  Future<void> finishPasswordReset({
    required String token,
    required String newPassword,
  }) => _client.emailIdp.finishPasswordReset(
    finishPasswordResetToken: token,
    newPassword: newPassword,
  );
}

/// Bản dùng khi chưa kết nối server: mọi bước đều báo lỗi.
class OfflineAuthRepository implements AuthRepository {
  const OfflineAuthRepository();

  Never _offline() => throw StateError('Chưa kết nối máy chủ.');

  @override
  Future<UuidValue> startRegistration({required String email}) async =>
      _offline();

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue requestId,
    required String code,
  }) async => _offline();

  @override
  Future<void> finishRegistration({
    required String token,
    required String password,
  }) async => _offline();

  @override
  Future<void> saveNames({
    required String fullName,
    required String userName,
  }) async => _offline();

  @override
  Future<UuidValue> startPasswordReset({required String email}) async =>
      _offline();

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue requestId,
    required String code,
  }) async => _offline();

  @override
  Future<void> finishPasswordReset({
    required String token,
    required String newPassword,
  }) async => _offline();
}
