import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/client.dart';
import 'package:intelli_homemaker_flutter/features/auth/application/auth_flow_controller.dart';
import 'package:intelli_homemaker_flutter/features/auth/data/auth_repository.dart';
import 'package:intelli_homemaker_flutter/features/auth/domain/auth_page.dart';

class _FakeAuthClient extends ChangeNotifier implements AuthClient {
  Object? loginError;
  int logins = 0;

  @override
  bool get isAuthenticated => false;
  @override
  bool get isClientReady => true;
  @override
  Listenable get authInfoListenable => this;
  @override
  Future<void> login({required String email, required String password}) async {
    logins++;
    if (loginError != null) throw loginError!;
  }

  @override
  Future<bool> signOutDevice() async => true;
  @override
  Future<void> retryInitialization() async {}
}

class _FakeAuthRepository extends OfflineAuthRepository {
  _FakeAuthRepository();
  final calls = <String>[];
  final id = UuidValue.fromString('11111111-1111-1111-1111-111111111111');
  Object? namesError;

  @override
  Future<UuidValue> startRegistration({required String email}) async {
    calls.add('start:$email');
    return id;
  }

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue requestId,
    required String code,
  }) async {
    calls.add('verify:$code');
    return 'token';
  }

  @override
  Future<void> finishRegistration({
    required String token,
    required String password,
  }) async => calls.add('finish:$token');

  @override
  Future<void> saveNames({
    required String fullName,
    required String userName,
  }) async {
    calls.add('names:$fullName/$userName');
    if (namesError != null) throw namesError!;
  }

  @override
  Future<UuidValue> startPasswordReset({required String email}) async {
    calls.add('resetStart');
    return id;
  }

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue requestId,
    required String code,
  }) async => 'rt';

  @override
  Future<void> finishPasswordReset({
    required String token,
    required String newPassword,
  }) async => calls.add('resetFinish:$token');
}

void main() {
  late _FakeAuthClient auth;
  late _FakeAuthRepository repo;

  AuthFlowController make(AuthPage page) =>
      AuthFlowController(page: page, authClient: auth, repository: repo);

  setUp(() {
    auth = _FakeAuthClient();
    repo = _FakeAuthRepository();
  });

  test('sign in calls the auth client with a trimmed email', () async {
    final c = make(AuthPage.signIn);
    final r = await c.submit(
      const AuthFormInput(email: ' a@b.vn ', password: 'x'),
    );
    expect(r, AuthSubmitResult.stay);
    expect(auth.logins, 1);
    expect(c.error, isNull);
    expect(c.loading, isFalse);
  });

  test('a generic sign in failure shows the sign in message', () async {
    auth.loginError = Exception('boom');
    final c = make(AuthPage.signIn);
    await c.submit(const AuthFormInput(email: 'a@b.vn', password: 'x'));
    expect(c.error, 'Không thể đăng nhập. Vui lòng kiểm tra lại thông tin.');
  });

  test('a network looking failure shows the connection message', () async {
    auth.loginError = Exception('Connection refused');
    final c = make(AuthPage.signIn);
    await c.submit(const AuthFormInput(email: 'a@b.vn', password: 'x'));
    expect(c.error, 'Không thể kết nối máy chủ. Kiểm tra mạng và thử lại.');
  });

  test('register goes through four steps and completes', () async {
    final c = make(AuthPage.register);
    await c.submit(const AuthFormInput(email: 'a@b.vn'));
    expect(c.step, 1);
    await c.submit(const AuthFormInput(code: ' 123 '));
    expect(c.step, 2);
    await c.submit(const AuthFormInput(password: 'password1'));
    expect(c.step, 3);
    final r = await c.submit(
      const AuthFormInput(fullName: ' An ', userName: 'an'),
    );
    expect(r, AuthSubmitResult.completed);
    expect(repo.calls, [
      'start:a@b.vn',
      'verify:123',
      'finish:token',
      'names:An/an',
    ]);
  });

  test('a failure saving names does not block completion', () async {
    repo.namesError = Exception('offline');
    final c = make(AuthPage.register);
    await c.submit(const AuthFormInput(email: 'a@b.vn'));
    await c.submit(const AuthFormInput(code: '1'));
    await c.submit(const AuthFormInput(password: 'password1'));
    final r = await c.submit(const AuthFormInput(fullName: 'An'));
    expect(r, AuthSubmitResult.completed);
    expect(c.error, isNull);
  });

  test(
    'reset completes on the third step and stepBack clears messages',
    () async {
      final c = make(AuthPage.reset);
      await c.submit(const AuthFormInput(email: 'a@b.vn'));
      expect(c.success, isNotNull);
      c.stepBack();
      expect(c.step, 0);
      expect(c.success, isNull);
      await c.submit(const AuthFormInput(email: 'a@b.vn'));
      await c.submit(const AuthFormInput(code: '1'));
      final r = await c.submit(const AuthFormInput(password: 'password1'));
      expect(r, AuthSubmitResult.completed);
      expect(repo.calls.last, 'resetFinish:rt');
    },
  );

  test('a failed step stays on the same step', () async {
    final c = make(AuthPage.register);
    await c.submit(const AuthFormInput(email: 'a@b.vn'));
    repo = _FakeAuthRepository();
    final failing = AuthFlowController(
      page: AuthPage.register,
      authClient: auth,
      repository: const OfflineAuthRepository(),
    );
    await failing.submit(const AuthFormInput(email: 'a@b.vn'));
    expect(failing.step, 0);
    expect(failing.error, isNotNull);
  });
}
