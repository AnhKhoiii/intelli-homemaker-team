import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/shared/shared.dart';

void main() {
  group('Shared Widgets', () {
    testWidgets('app cards have visible elevation without losing their shape', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: Card(child: Text('Card'))),
        ),
      );
      final material = tester.widget<Material>(
        find
            .descendant(of: find.byType(Card), matching: find.byType(Material))
            .first,
      );
      expect(material.elevation, greaterThan(1));
      expect(material.shape, isA<RoundedRectangleBorder>());
    });
    testWidgets('AppButton renders label and triggers onPressed', (
      tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              label: 'Thêm thực phẩm',
              icon: const Icon(Icons.add),
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Thêm thực phẩm'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      expect(pressed, isTrue);
    });

    testWidgets('AppButton renders loading indicator when isLoading is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppButton(
              label: 'Đang lưu',
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Đang lưu'), findsNothing);
    });

    testWidgets('AppOutlinedButton renders label and responds to tap', (
      tester,
    ) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppOutlinedButton(
              label: 'Hủy bỏ',
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Hủy bỏ'), findsOneWidget);
      await tester.tap(find.byType(AppOutlinedButton));
      expect(pressed, isTrue);
    });

    testWidgets('AppCounterButton handles increment/decrement taps', (
      tester,
    ) async {
      var count = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppCounterButton(
              icon: Icons.add,
              tooltip: 'Tăng',
              onPressed: () {
                count++;
              },
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
      await tester.tap(find.byType(AppCounterButton));
      expect(count, equals(1));
    });

    testWidgets('AppBadge renders badge variants with label', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppBadge(
                  label: 'Sắp hết hạn',
                  variant: AppBadgeVariant.warning,
                ),
                AppBadge(
                  label: 'Đã hết hạn',
                  variant: AppBadgeVariant.danger,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Sắp hết hạn'), findsOneWidget);
      expect(find.text('Đã hết hạn'), findsOneWidget);
    });

    testWidgets(
      'EmptyStateView renders icon, title, description, and action button',
      (tester) async {
        var actionTriggered = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EmptyStateView(
                icon: Icons.kitchen_outlined,
                title: 'Tủ lạnh trống',
                description: 'Chưa có thực phẩm nào được lưu trữ.',
                actionLabel: 'Thêm ngay',
                onActionPressed: () {
                  actionTriggered = true;
                },
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.kitchen_outlined), findsOneWidget);
        expect(find.text('Tủ lạnh trống'), findsOneWidget);
        expect(
          find.text('Chưa có thực phẩm nào được lưu trữ.'),
          findsOneWidget,
        );
        expect(find.text('Thêm ngay'), findsOneWidget);

        await tester.tap(find.text('Thêm ngay'));
        expect(actionTriggered, isTrue);
      },
    );

    testWidgets('SectionHeader renders title with indicator bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SectionHeader(
              title: 'HÔM NAY',
              color: AppColors.warning,
            ),
          ),
        ),
      );

      expect(find.text('HÔM NAY'), findsOneWidget);
    });
  });
}
