import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/assistant_launcher.dart';
import 'package:intelli_homemaker_flutter/shared/theme/app_tokens.dart';

void main() {
  group('snapToEdge', () {
    const screen = Size(400, 800);
    const button = Size(56, 56);
    const insets = EdgeInsets.only(top: 24, bottom: 16);

    test('hút về mép trái khi tâm nút ở nửa trái màn hình', () {
      final result = snapToEdge(
        const Offset(120, 300),
        screen,
        button,
        insets,
      );

      expect(result.dx, insets.left + AppSpacing.md);
      expect(result.dy, 300);
    });

    test('hút về mép phải khi tâm nút ở nửa phải màn hình', () {
      final result = snapToEdge(
        const Offset(260, 300),
        screen,
        button,
        insets,
      );

      expect(
        result.dx,
        screen.width - insets.right - button.width - AppSpacing.md,
      );
      expect(result.dy, 300);
    });

    test('kẹp tọa độ dọc trong vùng an toàn trên và dưới NavigationBar', () {
      final topClamped = snapToEdge(
        const Offset(20, -40),
        screen,
        button,
        insets,
      );
      expect(topClamped.dy, insets.top + AppSpacing.md);

      final bottomClamped = snapToEdge(
        const Offset(20, 780),
        screen,
        button,
        insets,
      );
      expect(
        bottomClamped.dy,
        screen.height -
            insets.bottom -
            kAssistantLauncherBottomReserve -
            button.height,
      );
    });

    test('tôn trọng vùng an toàn ngang (left/right insets)', () {
      const horizontalInsets = EdgeInsets.only(
        left: 32,
        right: 44,
        top: 24,
        bottom: 16,
      );
      final leftSnapped = snapToEdge(
        const Offset(80, 300),
        screen,
        button,
        horizontalInsets,
      );
      expect(leftSnapped.dx, 32 + AppSpacing.md);

      final rightSnapped = snapToEdge(
        const Offset(300, 300),
        screen,
        button,
        horizontalInsets,
      );
      expect(
        rightSnapped.dx,
        screen.width - 44 - button.width - AppSpacing.md,
      );
    });

    test('kẹp an toàn về minX trên màn hình quá hẹp (maxX == minX)', () {
      const narrowScreen = Size(72, 800);
      final result = snapToEdge(
        const Offset(50, 300),
        narrowScreen,
        button,
        insets,
      );
      expect(result.dx, insets.left + AppSpacing.md);
    });
  });

  group('AssistantLauncher widget', () {
    Widget buildLauncher(
      WidgetTester tester,
      ValueNotifier<VoidCallback?> action, {
      bool disableAnimations = false,
    }) {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      return MaterialApp(
        builder: (context, child) {
          final launcher = AssistantLauncher(
            action: action,
            child: child ?? const SizedBox.shrink(),
          );
          if (!disableAnimations) return launcher;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: launcher,
          );
        },
        home: const Scaffold(body: Center(child: Text('Nội dung'))),
      );
    }

    testWidgets('ẩn nút khi action là null', (tester) async {
      final action = ValueNotifier<VoidCallback?>(null);
      addTearDown(action.dispose);

      await tester.pumpWidget(buildLauncher(tester, action));

      expect(find.bySemanticsLabel('Mở trợ lý bếp'), findsNothing);
    });

    testWidgets('hiện nút khi action có giá trị và gọi callback khi chạm', (
      tester,
    ) async {
      var tapped = 0;
      final action = ValueNotifier<VoidCallback?>(() => tapped++);
      addTearDown(action.dispose);

      await tester.pumpWidget(buildLauncher(tester, action));

      final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
      expect(buttonFinder, findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.byIcon(Icons.smart_toy_outlined), findsNothing);

      await tester.tap(buttonFinder);
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('kéo rồi thả nút sẽ hút về mép gần nhất', (tester) async {
      final action = ValueNotifier<VoidCallback?>(() {});
      addTearDown(action.dispose);

      await tester.pumpWidget(buildLauncher(tester, action));

      final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
      final initialRect = tester.getRect(buttonFinder);
      expect(
        initialRect.right,
        closeTo(400 - AppSpacing.md, 0.1),
      );

      await tester.drag(buttonFinder, const Offset(-280, -200));
      await tester.pumpAndSettle();

      final snappedRect = tester.getRect(buttonFinder);
      expect(snappedRect.left, closeTo(AppSpacing.md, 0.1));
    });

    testWidgets(
      'kéo vượt quá mép trái rồi kéo ngược lại nút di chuyển ngay và hút đúng mép phải khi qua giữa',
      (tester) async {
        final action = ValueNotifier<VoidCallback?>(() {});
        addTearDown(action.dispose);

        await tester.pumpWidget(buildLauncher(tester, action));

        final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
        final gesture = await tester.startGesture(
          tester.getCenter(buttonFinder),
        );
        // Vượt ngưỡng pan rồi kéo sâu quá mép trái màn hình.
        await gesture.moveBy(const Offset(-30, 0));
        await tester.pump();
        await gesture.moveBy(const Offset(-500, 0));
        await tester.pump();

        expect(tester.getRect(buttonFinder).left, closeTo(0, 0.1));

        // Kéo ngược sang phải đúng một chiều rộng nút -> nút phải dịch chuyển ngay.
        await gesture.moveBy(const Offset(kAssistantLauncherSize, 0));
        await tester.pump();

        expect(
          tester.getRect(buttonFinder).left,
          closeTo(kAssistantLauncherSize, 0.1),
        );

        // Kéo tiếp sang phải vượt tâm màn hình (200px) rồi thả -> hút về mép phải.
        await gesture.moveBy(const Offset(200, 0));
        await tester.pump();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(
          tester.getRect(buttonFinder).right,
          closeTo(400 - AppSpacing.md, 0.1),
        );
      },
    );

    testWidgets(
      'chạm nút rồi xoay ngang màn hình nút vẫn giữ nguyên ở mép phải',
      (tester) async {
        var tapped = 0;
        final action = ValueNotifier<VoidCallback?>(() => tapped++);
        addTearDown(action.dispose);

        await tester.pumpWidget(buildLauncher(tester, action));

        final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
        await tester.tap(buttonFinder);
        await tester.pumpAndSettle();
        expect(tapped, 1);

        tester.view.physicalSize = const Size(800, 400);
        await tester.pumpAndSettle();

        expect(
          tester.getRect(buttonFinder).right,
          closeTo(800 - AppSpacing.md, 0.1),
        );
      },
    );

    testWidgets(
      'nhấn giữ chuyển nút sang mép đối diện (không cần kéo) và tôn trọng tắt hiệu ứng',
      (tester) async {
        final action = ValueNotifier<VoidCallback?>(() {});
        addTearDown(action.dispose);

        await tester.pumpWidget(
          buildLauncher(tester, action, disableAnimations: true),
        );

        final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
        final size = tester.getSize(buttonFinder);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));

        // Đang ở mép phải, nhấn giữ để chuyển ngay sang mép trái (duration = 0).
        await tester.longPress(buttonFinder);
        await tester.pump();

        expect(
          tester.getRect(buttonFinder).left,
          closeTo(AppSpacing.md, 0.1),
        );
      },
    );

    testWidgets(
      'trình đọc màn hình có thể kích hoạt chạm và hành động đổi mép trên nút trợ lý',
      (tester) async {
        final handle = tester.ensureSemantics();
        try {
          final action = ValueNotifier<VoidCallback?>(() {});
          addTearDown(action.dispose);

          await tester.pumpWidget(buildLauncher(tester, action));

          final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
          expect(buttonFinder, findsOneWidget);

          final data = tester.getSemantics(buttonFinder).getSemanticsData();
          expect(data.hasAction(SemanticsAction.tap), isTrue);
          expect(data.customSemanticsActionIds, isNotNull);
          expect(data.customSemanticsActionIds, isNotEmpty);
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets(
      'action trở thành null giữa lúc kéo sẽ đặt lại trạng thái kéo và nút hút về mép khi hiện lại',
      (tester) async {
        final action = ValueNotifier<VoidCallback?>(() {});
        addTearDown(action.dispose);

        await tester.pumpWidget(buildLauncher(tester, action));

        final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
        final gesture = await tester.startGesture(
          tester.getCenter(buttonFinder),
        );
        // Kéo nút ra giữa màn hình rồi cho action về null trước khi thả tay.
        await gesture.moveBy(const Offset(-30, 0));
        await tester.pump();
        await gesture.moveBy(const Offset(-140, -100));
        await tester.pump();

        action.value = null;
        await tester.pump();
        await gesture.up();
        await tester.pump();

        expect(buttonFinder, findsNothing);

        // Khi action có lại, nút phải ở trạng thái nghỉ và hút sát mép.
        action.value = () {};
        await tester.pumpAndSettle();

        final rect = tester.getRect(buttonFinder);
        final isSnappedLeft = (rect.left - AppSpacing.md).abs() < 0.1;
        final isSnappedRight = (rect.right - (400 - AppSpacing.md)).abs() < 0.1;
        expect(isSnappedLeft || isSnappedRight, isTrue);
      },
    );

    testWidgets(
      'kéo dọc theo mép phải rồi xoay ngang màn hình nút vẫn giữ nguyên ở mép phải',
      (tester) async {
        final action = ValueNotifier<VoidCallback?>(() {});
        addTearDown(action.dispose);

        await tester.pumpWidget(buildLauncher(tester, action));

        final buttonFinder = find.bySemanticsLabel('Mở trợ lý bếp');
        await tester.drag(buttonFinder, const Offset(0, -200));
        await tester.pumpAndSettle();

        expect(
          tester.getRect(buttonFinder).right,
          closeTo(400 - AppSpacing.md, 0.1),
        );

        tester.view.physicalSize = const Size(800, 400);
        await tester.pumpAndSettle();

        expect(
          tester.getRect(buttonFinder).right,
          closeTo(800 - AppSpacing.md, 0.1),
        );
      },
    );
  });
}
