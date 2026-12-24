import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/admin_main.dart';

void main() {
  testWidgets('navigation works on a narrow viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AdminApp());
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Thực phẩm'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thêm thực phẩm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin can add and find a food', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AdminApp());
    await tester.tap(find.text('Xem thực phẩm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm thực phẩm'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên thực phẩm'),
      'Bí đỏ',
    );
    await tester.tap(
      find.widgetWithText(DropdownButtonFormField<String>, 'Danh mục'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rau củ').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(DropdownButtonFormField<String>, 'Đơn vị'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('kg').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mô tả (tùy chọn)'),
      'Bí đỏ tươi',
    );
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Bí đỏ'), findsOneWidget);
    expect(find.text('Rau củ · kg · Bí đỏ tươi'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'không tồn tại');
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy dữ liệu phù hợp.'), findsOneWidget);
  });
}
