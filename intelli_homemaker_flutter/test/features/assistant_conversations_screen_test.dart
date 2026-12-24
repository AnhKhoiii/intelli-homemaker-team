import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/assistant_conversations_screen.dart';

class _ControlledRepository extends MockAssistantRepository {
  _ControlledRepository() : super(consented: true);

  final List<String> deleteCalls = [];
  Completer<void>? pendingDelete;

  @override
  Future<void> deleteConversation(String id) async {
    deleteCalls.add(id);
    if (pendingDelete != null) {
      await pendingDelete!.future;
    }
    await super.deleteConversation(id);
  }
}

Future<ConversationPickerResult? Function()> _pumpPicker(
  WidgetTester tester, {
  required MockAssistantRepository repository,
  String? currentConversationId,
  ValueChanged<String>? onDeleted,
}) async {
  ConversationPickerResult? picked;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              picked = await Navigator.of(context)
                  .push<ConversationPickerResult>(
                    MaterialPageRoute<ConversationPickerResult>(
                      builder: (_) => AssistantConversationsScreen(
                        repository: repository,
                        currentConversationId: currentConversationId,
                        onDeleted: onDeleted,
                      ),
                    ),
                  );
            },
            child: const Text('Mở danh sách'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở danh sách'));
  await tester.pumpAndSettle();
  return () => picked;
}

void main() {
  testWidgets(
    'shows conversation titles, opens on tap, and deletes after swipe + confirm',
    (tester) async {
      final repository = MockAssistantRepository(consented: true);
      final first = await repository.ask(question: 'Tủ lạnh còn gì?');
      final second = await repository.ask(question: 'Hôm nay nấu món gì?');
      final deletedIds = <String>[];

      final picked = await _pumpPicker(
        tester,
        repository: repository,
        currentConversationId: second.conversationId,
        onDeleted: deletedIds.add,
      );

      // Hiện cả hai tiêu đề.
      expect(find.text('Tủ lạnh còn gì?'), findsOneWidget);
      expect(find.text('Hôm nay nấu món gì?'), findsOneWidget);

      // Vuốt xóa cuộc đầu tiên rồi xác nhận.
      await tester.drag(
        find.text('Tủ lạnh còn gì?'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Xóa cuộc trò chuyện?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Xóa'));
      await tester.pumpAndSettle();

      expect(find.text('Tủ lạnh còn gì?'), findsNothing);
      expect(deletedIds, [first.conversationId]);
      expect(await repository.listConversations(), hasLength(1));

      // Bấm vào cuộc còn lại để mở.
      await tester.tap(find.text('Hôm nay nấu món gì?'));
      await tester.pumpAndSettle();

      expect(picked(), isNotNull);
      expect(picked()!.startNew, isFalse);
      expect(picked()!.conversationId, second.conversationId);
    },
  );

  testWidgets('new conversation button returns startNew result', (
    tester,
  ) async {
    final repository = MockAssistantRepository(consented: true);
    await repository.ask(question: 'Một cuộc cũ');

    final picked = await _pumpPicker(tester, repository: repository);

    await tester.tap(find.text('Cuộc trò chuyện mới'));
    await tester.pumpAndSettle();

    expect(picked()?.startNew, isTrue);
    expect(picked()?.conversationId, isNull);
  });

  testWidgets(
    'visible delete button deletes without swiping and meets 48dp target size',
    (tester) async {
      final repository = MockAssistantRepository(consented: true);
      final conv = await repository.ask(question: 'Xóa bằng nút');
      final deletedIds = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: AssistantConversationsScreen(
            repository: repository,
            currentConversationId: conv.conversationId,
            onDeleted: deletedIds.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final deleteButton = find.byTooltip('Xóa cuộc trò chuyện');
      expect(deleteButton, findsOneWidget);
      final buttonSize = tester.getSize(deleteButton);
      expect(buttonSize.width, greaterThanOrEqualTo(48));
      expect(buttonSize.height, greaterThanOrEqualTo(48));

      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      expect(find.text('Xóa cuộc trò chuyện?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Xóa'));
      await tester.pumpAndSettle();

      expect(find.text('Xóa bằng nút'), findsNothing);
      expect(deletedIds, [conv.conversationId]);
    },
  );

  testWidgets(
    'guards in-flight delete by disabling row tap and delete button',
    (tester) async {
      final repository = _ControlledRepository()
        ..pendingDelete = Completer<void>();
      final conv = await repository.ask(question: 'Đang xóa');
      final picked = await _pumpPicker(tester, repository: repository);

      await tester.tap(find.byTooltip('Xóa cuộc trò chuyện'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Xóa'));
      await tester.pumpAndSettle();

      expect(repository.deleteCalls, [conv.conversationId]);

      // While delete is in flight, tapping delete again or tapping the row does nothing.
      await tester.tap(find.byTooltip('Xóa cuộc trò chuyện'));
      await tester.pump();
      expect(find.text('Xóa cuộc trò chuyện?'), findsNothing);

      await tester.tap(find.text('Đang xóa'));
      await tester.pumpAndSettle();
      expect(picked(), isNull);
      expect(find.text('Đang xóa'), findsOneWidget);

      repository.pendingDelete!.complete();
      await tester.pumpAndSettle();

      expect(repository.deleteCalls, [conv.conversationId]);
      expect(find.text('Đang xóa'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets('swipe delete removes row in onDismissed, not confirmDismiss', (
    tester,
  ) async {
    final repository = MockAssistantRepository(consented: true);
    await repository.ask(question: 'Vuốt để xóa');

    await tester.pumpWidget(
      MaterialApp(home: AssistantConversationsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.text('Vuốt để xóa'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Xóa'));
    // One frame after confirmDismiss resolves, Dismissible should still be
    // mounted while running its collapse animation before onDismissed fires.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(Dismissible), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Vuốt để xóa'), findsNothing);
  });
}
