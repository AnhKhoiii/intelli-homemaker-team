import 'package:intelli_homemaker_flutter/features/settings/data/account_repository.dart';
import 'package:intelli_homemaker_flutter/shared/data/image_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/pages/edit_profile_screen.dart';

Widget createEditProfileApp() {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: EditProfileScreen(
      accountRepository: MockAccountRepository(),
      imageRepository: const OfflineImageRepository(),
    ),
  );
}

void main() {
  group('EditProfileScreen avatar image interactions', () {
    testWidgets('renders avatar action button and opens picker dialog', (
      tester,
    ) async {
      await tester.pumpWidget(createEditProfileApp());
      await tester.pumpAndSettle();

      final pickBtn = find.text('Tải ảnh đại diện');
      expect(pickBtn, findsOneWidget);

      await tester.tap(pickBtn);
      await tester.pumpAndSettle();

      expect(find.text('Chọn ảnh đại diện'), findsOneWidget);
      expect(find.text('Chọn tệp từ thiết bị'), findsOneWidget);
      expect(find.text('Bánh kếp (Pancakes)'), findsOneWidget);
    });

    testWidgets('picking preset image updates avatar and shows remove button', (
      tester,
    ) async {
      await tester.pumpWidget(createEditProfileApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tải ảnh đại diện'));
      await tester.pumpAndSettle();

      // Tap preset sample
      await tester.tap(find.text('Bánh kếp (Pancakes)'));
      await tester.pumpAndSettle();

      expect(find.text('Đổi ảnh'), findsOneWidget);
      expect(find.text('Gỡ ảnh'), findsOneWidget);

      // Tap Gỡ ảnh
      await tester.tap(find.text('Gỡ ảnh'));
      await tester.pumpAndSettle();

      expect(find.text('Tải ảnh đại diện'), findsOneWidget);
      expect(find.text('Gỡ ảnh'), findsNothing);
    });
  });
}
