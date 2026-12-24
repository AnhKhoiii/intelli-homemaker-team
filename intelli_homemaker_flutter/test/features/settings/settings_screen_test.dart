import 'package:intelli_homemaker_flutter/client.dart' show OfflineAuthClient;
import 'package:intelli_homemaker_flutter/features/auth/data/auth_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/account_repository.dart';
import 'package:intelli_homemaker_flutter/shared/data/image_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/settings_screen.dart';

Widget createSettingsScreen({
  required SettingsController settingsController,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: SettingsScreen(
        accountRepository: MockAccountRepository(),
        imageRepository: const OfflineImageRepository(),
        authRepository: const OfflineAuthRepository(),
        authClient: const OfflineAuthClient(),
        settingsController: settingsController,
      ),
    ),
  );
}

void main() {
  group('SettingsScreen Widget Tests', () {
    late MockSettingsRepository repository;
    late SettingsController settingsController;

    setUp(() {
      repository = MockSettingsRepository();
      settingsController = SettingsController(repository: repository);
    });

    tearDown(() {
      settingsController.dispose();
    });

    testWidgets('renders profile card and settings groups', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await settingsController.load();

      await tester.pumpWidget(
        createSettingsScreen(settingsController: settingsController),
      );
      await tester.pumpAndSettle();

      // Profile header card with controller data
      expect(find.text('Minh Châu'), findsOneWidget);
      expect(find.text('Đổi thông tin tên & avatar ›'), findsOneWidget);

      // Section groups
      expect(find.text('Tài khoản'), findsOneWidget);
      expect(find.text('Đổi mật khẩu'), findsOneWidget);
      expect(find.text('Liên kết tài khoản'), findsOneWidget);
      expect(find.text('Xóa tài khoản'), findsOneWidget);
      expect(find.text('Đăng xuất'), findsOneWidget);

      // Preferences group
      expect(find.text('Âm thanh'), findsOneWidget);
    });

    testWidgets('tapping profile card navigates to EditProfileScreen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await settingsController.load();

      await tester.pumpWidget(
        createSettingsScreen(settingsController: settingsController),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đổi thông tin tên & avatar ›'));
      await tester.pumpAndSettle();

      expect(find.text('Thông tin cá nhân'), findsOneWidget);
      expect(find.text('Họ và tên'), findsOneWidget);
      expect(find.text('Tên hiển thị / Biệt danh'), findsOneWidget);

      // Pop back
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Cài đặt'), findsOneWidget);
    });

    testWidgets('tapping Đổi mật khẩu navigates to ChangePasswordScreen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await settingsController.load();

      await tester.pumpWidget(
        createSettingsScreen(settingsController: settingsController),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đổi mật khẩu'));
      await tester.pumpAndSettle();

      expect(find.text('Đổi mật khẩu'), findsWidgets);
      expect(find.text('Bước 1: Nhận mã OTP'), findsOneWidget);

      // Pop back
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Cài đặt'), findsOneWidget);
    });

    testWidgets(
      'tapping Liên kết tài khoản navigates to AccountLinkingScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await settingsController.load();

        await tester.pumpWidget(
          createSettingsScreen(settingsController: settingsController),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Liên kết tài khoản'));
        await tester.pumpAndSettle();

        expect(find.text('Google Account'), findsOneWidget);
        expect(find.text('Apple ID'), findsOneWidget);

        // Pop back
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Cài đặt'), findsOneWidget);
      },
    );

    testWidgets('tapping Đăng xuất shows confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await settingsController.load();

      await tester.pumpWidget(
        createSettingsScreen(settingsController: settingsController),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();

      expect(
        find.text('Bạn có chắc chắn muốn đăng xuất khỏi thiết bị này không?'),
        findsOneWidget,
      );
      expect(find.text('Hủy'), findsOneWidget);

      // Dismiss dialog
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bạn có chắc chắn muốn đăng xuất khỏi thiết bị này không?'),
        findsNothing,
      );
    });
  });
}
