import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/food_catalog_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/reminders_screen.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/food_card.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/fridge_item_editor_sheet.dart';
import 'package:intelli_homemaker_flutter/features/home/application/home_controller.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/shared/utils/vietnam_date.dart';
import 'package:intelli_homemaker_flutter/shared/widgets/vietnam_date_hint.dart';

/// 20:00 ngày 06/12 ở UTC-5, tức 08:00 ngày 07/12 giờ Việt Nam.
DateTime _clock() => DateTime.utc(2026, 12, 7, 1);

FridgeItem _item(DateTime expiry) => FridgeItem(
  id: 'item_1',
  foodId: 'food_milk',
  name: 'Sữa tươi',
  iconKey: 'milk',
  unitName: 'hộp',
  quantity: 1,
  expiryDate: expiry,
  note: '',
);

void main() {
  test('today changes at Vietnam midnight', () {
    expect(
      vietnamToday(now: DateTime.utc(2026, 12, 6, 16, 59, 59)),
      DateTime.utc(2026, 12, 6),
    );
    expect(
      vietnamToday(now: DateTime.utc(2026, 12, 6, 17)),
      DateTime.utc(2026, 12, 7),
    );
  });

  test('counts and adds calendar days', () {
    expect(daysBetween(DateTime(2026, 3, 8), DateTime(2026, 3, 9)), 1);
    expect(
      addCalendarDays(DateTime.utc(2026, 12, 30), 3),
      DateTime.utc(2027, 1, 2),
    );
  });

  test(
    'formats the calendar date and crosses the year without a timezone shift',
    () {
      expect(formatVietnamDate(DateTime.utc(2027, 1, 2)), '02/01/2027');
      expect(
        vietnamCalendarDate(DateTime.utc(2026, 12, 31, 16, 59, 59)),
        DateTime.utc(2026, 12, 31),
      );
      expect(
        vietnamCalendarDate(DateTime.utc(2026, 12, 31, 17)),
        DateTime.utc(2027, 1, 1),
      );
    },
  );

  test('controllers use the injected clock', () async {
    final fridge = FridgeController(
      repository: MockFridgeRepository(clock: _clock),
      clock: _clock,
    );
    final home = HomeController(
      repository: MockHomeRepository(clock: _clock),
      clock: _clock,
    );
    await fridge.load();

    expect(fridge.today, DateTime.utc(2026, 12, 7));
    // Hôm nay, còn 2 ngày, đã hết hạn.
    expect(fridge.attentionCount, 3);
    expect(home.selectedDate, DateTime.utc(2026, 12, 7));
  });

  testWidgets('an item expiring on the Vietnam today says so', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 240,
            child: FoodCard(
              item: _item(DateTime.utc(2026, 12, 7)),
              today: vietnamToday(now: _clock()),
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Hôm nay'), findsOneWidget);
  });

  testWidgets('reminders group items by the Vietnam today', (tester) async {
    final controller = FridgeController(
      repository: MockFridgeRepository(clock: _clock),
      clock: _clock,
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(home: RemindersScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('HÔM NAY · 07/12'), findsOneWidget);
  });

  testWidgets('the picker opens on an expiry older than a year', (
    tester,
  ) async {
    final controller = FridgeController(
      repository: MockFridgeRepository(clock: _clock),
      clock: _clock,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FridgeItemEditorSheet(
            controller: controller,
            catalogItem: const FoodCatalogItem(
              id: 'food_milk',
              name: 'Sữa tươi',
              categoryName: 'Sữa & Bơ sữa',
              unitName: 'hộp',
              tracksQuantity: true,
              iconKey: 'milk',
            ),
            itemToEdit: _item(DateTime.utc(2024, 1, 15)),
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('15/01/2024'));
    await tester.tap(find.text('15/01/2024'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('the hint shows only outside the Vietnam offset', (tester) async {
    Future<void> pump(Duration offset) => tester.pumpWidget(
      MaterialApp(home: VietnamDateHint(offset: offset)),
    );

    await pump(const Duration(hours: -5));
    expect(find.text('Ngày tính theo giờ Việt Nam'), findsOneWidget);

    await pump(const Duration(hours: 7));
    expect(find.text('Ngày tính theo giờ Việt Nam'), findsNothing);
  });
}
