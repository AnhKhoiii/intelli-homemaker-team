import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/admin/admin_wiring.dart';
import 'package:intelli_homemaker_flutter/features/admin/presentation/admin_access_gate.dart';
import 'package:intelli_homemaker_flutter/features/admin/presentation/admin_screen.dart';

void main() {
  testWidgets('admin screen opens a section and lists demo data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdminScreen(createWorkspace: createDemoAdminWorkspace),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Xin chào, quản trị viên!'), findsOneWidget);

    await tester.tap(find.text('Thực phẩm').first);
    await tester.pumpAndSettle();
    expect(find.text('Cà chua'), findsOneWidget);
    expect(find.text('Thêm thực phẩm'), findsOneWidget);
  });

  testWidgets('gate blocks accounts without the admin scope', (tester) async {
    var scopes = <String>{'user'};
    final changes = ValueNotifier(0);
    await tester.pumpWidget(
      MaterialApp(
        home: AdminAccessGate(
          authChanges: changes,
          readScopes: () => scopes,
          onSignOut: () {},
          adminBuilder: (_) => const Text('ADMIN'),
        ),
      ),
    );
    expect(find.text('Không có quyền quản trị'), findsOneWidget);
    expect(find.text('ADMIN'), findsNothing);

    scopes = {'admin'};
    changes.value++;
    await tester.pump();
    expect(find.text('ADMIN'), findsOneWidget);
  });
}
