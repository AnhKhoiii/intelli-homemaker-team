import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import '../../../client.dart';
import '../data/auth_repository.dart';
import '../domain/auth_page.dart';

/// Kết quả của một lần bấm nút chính.
enum AuthSubmitResult {
  /// Còn bước tiếp theo, hoặc đã báo lỗi.
  stay,

  /// Luồng đã xong, màn hình nên đóng lại với kết quả `true`.
  completed,
}

const _networkMessage = 'Không thể kết nối máy chủ. Kiểm tra mạng và thử lại.';

/// Luồng đăng nhập, đăng ký và đặt lại mật khẩu, tách khỏi phần hiển thị.
class AuthFlowController extends ChangeNotifier {
  AuthFlowController({
    required this.page,
    required this.authClient,
    required this.repository,
  });

  final AuthPage page;
  final AuthClient authClient;
  final AuthRepository repository;

  int _step = 0;
  bool _loading = false;
  bool _disposed = false;
  String? _error;
  String? _success;
  bool _credentialsRejected = false;
  UuidValue? _requestId;
  String? _flowToken;

  int get step => _step;
  bool get loading => _loading;
  String? get error => _error;
  String? get success => _success;

  /// `true` khi lần đăng nhập vừa rồi bị từ chối vì sai email hoặc mật khẩu,
  /// để màn hình đưa con trỏ về ô mật khẩu.
  bool get credentialsRejected => _credentialsRejected;

  int get stepCount => page == AuthPage.register ? 4 : 3;

  void clearError() {
    if (_error == null) return;
    _error = null;
    _notify();
  }

  void showSuccess(String message) {
    _success = message;
    _error = null;
    _notify();
  }

  /// Lùi một bước, xóa thông báo.
  void stepBack() {
    if (_step == 0) return;
    _step--;
    _success = null;
    _error = null;
    _notify();
  }

  Future<AuthSubmitResult> submit(AuthFormInput input) async {
    if (_loading) return AuthSubmitResult.stay;
    _loading = true;
    _error = null;
    _success = null;
    _credentialsRejected = false;
    _notify();

    var result = AuthSubmitResult.stay;
    try {
      result = switch (page) {
        AuthPage.signIn => await _signIn(input),
        AuthPage.register => await _register(input),
        AuthPage.reset => await _reset(input),
      };
    } on EmailAccountLoginException catch (e) {
      _credentialsRejected = true;
      _error = e.reason == EmailAccountLoginExceptionReason.tooManyAttempts
          ? 'Bạn đã thử đăng nhập sai quá nhiều lần. Vui lòng thử lại sau.'
          : 'Email hoặc mật khẩu chưa chính xác. Vui lòng kiểm tra lại.';
    } on AuthUserBlockedException catch (_) {
      _error = 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.';
    } on ServerpodClientNetworkException catch (_) {
      _error = _networkMessage;
    } on SocketException catch (_) {
      _error = _networkMessage;
    } catch (e) {
      _error = _looksLikeNetworkError(e)
          ? _networkMessage
          : page == AuthPage.signIn
          ? 'Không thể đăng nhập. Vui lòng kiểm tra lại thông tin.'
          : 'Không thể hoàn tất yêu cầu. Kiểm tra thông tin hoặc mã xác minh rồi thử lại.';
    } finally {
      _loading = false;
      _notify();
    }
    return result;
  }

  bool _looksLikeNetworkError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('socket') ||
        msg.contains('connection') ||
        msg.contains('network') ||
        msg.contains('refused') ||
        msg.contains('timeout');
  }

  Future<AuthSubmitResult> _signIn(AuthFormInput input) async {
    await authClient.login(
      email: input.email.trim(),
      password: input.password,
    );
    return AuthSubmitResult.stay;
  }

  Future<AuthSubmitResult> _register(AuthFormInput input) async {
    switch (_step) {
      case 0:
        _requestId = await repository.startRegistration(
          email: input.email.trim(),
        );
        _step = 1;
        _success = 'Nếu email có thể đăng ký, mã xác minh đã được gửi.';
      case 1:
        _flowToken = await repository.verifyRegistrationCode(
          requestId: _requestId!,
          code: input.code.trim(),
        );
        _step = 2;
        _success = null;
      case 2:
        await repository.finishRegistration(
          token: _flowToken!,
          password: input.password,
        );
        _step = 3;
        _success =
            'Tạo tài khoản thành công! Hãy điền thông tin để hoàn tất hồ sơ.';
        _error = null;
      default:
        try {
          await repository.saveNames(
            fullName: input.fullName.trim(),
            userName: input.userName.trim(),
          );
        } catch (_) {
          // Không chặn người dùng nếu cập nhật tên gặp lỗi mạng tạm thời
        }
        return AuthSubmitResult.completed;
    }
    return AuthSubmitResult.stay;
  }

  Future<AuthSubmitResult> _reset(AuthFormInput input) async {
    switch (_step) {
      case 0:
        _requestId = await repository.startPasswordReset(
          email: input.email.trim(),
        );
        _step = 1;
        _success =
            'Nếu email được đăng ký, hướng dẫn đặt lại mật khẩu đã được gửi.';
      case 1:
        _flowToken = await repository.verifyPasswordResetCode(
          requestId: _requestId!,
          code: input.code.trim(),
        );
        _step = 2;
        _success = null;
      default:
        await repository.finishPasswordReset(
          token: _flowToken!,
          newPassword: input.password,
        );
        return AuthSubmitResult.completed;
    }
    return AuthSubmitResult.stay;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
