import 'package:intelli_homemaker_flutter/features/auth/data/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/client.dart';
import 'package:intelli_homemaker_flutter/features/auth/presentation/sign_in_screen.dart';
import 'package:intelli_homemaker_flutter/shared/widgets/app_button.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

class FakeAuthClient extends ChangeNotifier implements AuthClient {
  FakeAuthClient({
    bool initialAuthenticated = false,
    this.isReady = true,
  }) : _authenticated = initialAuthenticated;

  bool _authenticated;
  final bool isReady;
  String? lastLoginEmail;
  String? lastLoginPassword;
  Object? errorToThrow;
  int retryCount = 0;
  bool signedOut = false;

  @override
  bool get isAuthenticated => _authenticated;

  @override
  bool get isClientReady => isReady;

  @override
  Listenable get authInfoListenable => this;

  @override
  Future<void> login({required String email, required String password}) async {
    lastLoginEmail = email;
    lastLoginPassword = password;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    _authenticated = true;
    notifyListeners();
  }

  @override
  Future<bool> signOutDevice() async {
    signedOut = true;
    _authenticated = false;
    notifyListeners();
    return true;
  }

  @override
  Future<void> retryInitialization() async {
    retryCount++;
  }
}

void main() {
  Widget buildTestableWidget({
    required AuthClient authClient,
    Widget? child,
  }) {
    return MaterialApp(
      home: SignInScreen(
        authClient: authClient,
        authRepository: const OfflineAuthRepository(),
        signedInBuilder: (_) => child ?? const Text('APP_HOME_CONTENT'),
      ),
    );
  }

  Future<void> navigateToLoginForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final onboardingLogin = find.widgetWithText(AppButton, 'Đăng nhập');
    await tester.ensureVisible(onboardingLogin);
    await tester.tap(onboardingLogin);
    await tester.pumpAndSettle();
  }

  group('SignInScreen Authentication Tests', () {
    testWidgets('Uninitialized client displays error view with retry button', (
      tester,
    ) async {
      final fakeAuth = FakeAuthClient(isReady: false);
      await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
      await tester.pumpAndSettle();

      expect(find.text('APP_HOME_CONTENT'), findsNothing);
      expect(
        find.textContaining('Không thể kết nối đến máy chủ'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);

      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      expect(fakeAuth.retryCount, 1);
    });

    testWidgets(
      'Session restore: already authenticated displays app home directly',
      (tester) async {
        final fakeAuth = FakeAuthClient(initialAuthenticated: true);
        await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
        await tester.pumpAndSettle();

        expect(find.text('APP_HOME_CONTENT'), findsOneWidget);
        expect(find.text('Đăng nhập'), findsNothing);
      },
    );

    testWidgets('Valid login calls authClient.login and reveals app child', (
      tester,
    ) async {
      final fakeAuth = FakeAuthClient();
      await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
      await tester.pumpAndSettle();

      await navigateToLoginForm(tester);

      // Enter email and password
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      // Submit
      final submitBtn = find.widgetWithText(AppButton, 'Đăng nhập');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(fakeAuth.lastLoginEmail, 'user@example.com');
      expect(fakeAuth.lastLoginPassword, 'password123');
      expect(find.text('APP_HOME_CONTENT'), findsOneWidget);
    });

    testWidgets('Invalid credentials displays error and does not unlock app', (
      tester,
    ) async {
      final fakeAuth = FakeAuthClient()
        ..errorToThrow = EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.invalidCredentials,
        );

      await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
      await tester.pumpAndSettle();

      await navigateToLoginForm(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'wrong_secret_123',
      );

      final submitBtn = find.widgetWithText(AppButton, 'Đăng nhập');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('APP_HOME_CONTENT'), findsNothing);
      expect(
        find.textContaining('Email hoặc mật khẩu chưa chính xác'),
        findsOneWidget,
      );
      // Ensure secret password is never leaked into the error message banner
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_MessageBanner',
          ),
          matching: find.textContaining('wrong_secret_123'),
        ),
        findsNothing,
      );
    });

    testWidgets('Rate limit attempts displays error and does not unlock app', (
      tester,
    ) async {
      final fakeAuth = FakeAuthClient()
        ..errorToThrow = EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.tooManyAttempts,
        );

      await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
      await tester.pumpAndSettle();

      await navigateToLoginForm(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      final submitBtn = find.widgetWithText(AppButton, 'Đăng nhập');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('APP_HOME_CONTENT'), findsNothing);
      expect(
        find.textContaining('Bạn đã thử đăng nhập sai quá nhiều lần'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Blocked account displays blocked error and does not unlock app',
      (tester) async {
        final fakeAuth = FakeAuthClient()
          ..errorToThrow = AuthUserBlockedException();

        await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
        await tester.pumpAndSettle();

        await navigateToLoginForm(tester);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'user@example.com',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'password123');

        final submitBtn = find.widgetWithText(AppButton, 'Đăng nhập');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(find.text('APP_HOME_CONTENT'), findsNothing);
        expect(find.textContaining('Tài khoản đã bị khóa'), findsOneWidget);
      },
    );

    testWidgets('Network failure displays server connection error', (
      tester,
    ) async {
      final fakeAuth = FakeAuthClient()
        ..errorToThrow = const ServerpodClientNetworkException(
          'Connection refused',
        );

      await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
      await tester.pumpAndSettle();

      await navigateToLoginForm(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'user@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      final submitBtn = find.widgetWithText(AppButton, 'Đăng nhập');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('APP_HOME_CONTENT'), findsNothing);
      expect(find.textContaining('Không thể kết nối máy chủ'), findsOneWidget);
    });

    testWidgets('Sign out triggers listener and returns to auth gate', (
      tester,
    ) async {
      final fakeAuth = FakeAuthClient(initialAuthenticated: true);
      await tester.pumpWidget(buildTestableWidget(authClient: fakeAuth));
      await tester.pumpAndSettle();

      expect(find.text('APP_HOME_CONTENT'), findsOneWidget);

      await fakeAuth.signOutDevice();
      await tester.pumpAndSettle();

      expect(find.text('APP_HOME_CONTENT'), findsNothing);
      expect(find.text('Đăng nhập'), findsOneWidget);
    });
  });
}
