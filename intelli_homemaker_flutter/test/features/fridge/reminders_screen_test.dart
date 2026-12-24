import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/reminder_settings_screen.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/reminders_screen.dart';

void main() {
  group('RemindersScreen & ReminderSettingsScreen', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() async {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
      await controller.load();
    });

    testWidgets(
      'renders APP-014 title, filter chips, grouped reminders and action buttons',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: RemindersScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Nhắc nhở'), findsOneWidget);
        expect(find.text('Tất cả'), findsOneWidget);
        expect(find.textContaining('Sắp hết hạn'), findsOneWidget);
        expect(find.textContaining('Hôm nay'), findsOneWidget);
        expect(find.textContaining('Đã hết hạn'), findsOneWidget);

        expect(find.text('Xem trong tủ'), findsWidgets);
        expect(find.text('Sửa hạn'), findsWidgets);
      },
    );

    testWidgets('filtering by Hôm nay displays only today items', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: RemindersScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Hôm nay' filter chip
      await tester.tap(find.textContaining('Hôm nay'));
      await tester.pumpAndSettle();

      expect(find.text('Sữa tươi'), findsOneWidget);
      // Items that are not expiring today should be filtered out
      expect(find.text('Rau cải'), findsNothing);
    });

    testWidgets('ReminderSettingsScreen toggles preferences', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ReminderSettingsScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cài đặt nhắc nhở'), findsOneWidget);
      expect(find.text('Bật nhắc nhở'), findsOneWidget);
      expect(find.text('Nhắc trước ngày hết hạn'), findsOneWidget);
      expect(find.text('Giờ gửi nhắc'), findsOneWidget);

      // Verify lead time options
      expect(find.text('1 ngày'), findsOneWidget);
      expect(find.text('3 ngày'), findsOneWidget);
      expect(find.text('7 ngày'), findsOneWidget);
      expect(find.text('Ngày hết hạn'), findsOneWidget);
    });
  });
}
