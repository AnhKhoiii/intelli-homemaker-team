import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/quota_status.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/assistant_chat_screen.dart';

class _Repository extends MockAssistantRepository {
  _Repository() : super(consented: true);

  Future<QuotaStatus> Function() quotaResult = () async =>
      const QuotaStatus(dailyLimit: 3, remaining: 3);
  int quotaCalls = 0;
  AssistantFailure? failure;
  int? remaining = 2;
  String? lastConversationId;

  @override
  Future<QuotaStatus> getQuota() {
    quotaCalls++;
    return quotaResult();
  }

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    lastConversationId = conversationId;
    final error = failure;
    if (error != null) throw error;
    final left = remaining;
    return AssistantAnswer(
      text: 'ok',
      quota: left == null ? null : QuotaStatus(dailyLimit: 3, remaining: left),
    );
  }
}

const _exceeded = AssistantFailure(
  AssistantFailureKind.quotaExceeded,
  'Hết lượt rồi.',
);

void main() {
  late _Repository repository;
  late AssistantController controller;

  setUp(() {
    repository = _Repository();
    controller = AssistantController(repository: repository);
  });

  test('AC-8 quota follows each answer', () async {
    await controller.loadQuota();
    expect(controller.quotaLine, 'Còn 3/3 lượt hôm nay');

    await controller.send('Tủ còn gì?');

    expect(controller.quotaLine, 'Còn 2/3 lượt hôm nay');
  });

  test('AC-9 quotaExceeded locks sending without retry or history', () async {
    await controller.loadQuota();
    repository.failure = _exceeded;

    await controller.send('Câu bị từ chối');

    expect(controller.canSend, isFalse);
    expect(controller.messages.single.canRetry, isFalse);
    expect(controller.messages.single.error, 'Hết lượt rồi.');
    expect(controller.quotaLine, contains('dùng hết 3 lượt'));
    expect(await controller.send('Câu nữa'), isFalse);

    repository
      ..failure = null
      ..quotaResult = () async =>
          const QuotaStatus(dailyLimit: 3, remaining: 3);
    await controller.loadQuota();
    await controller.send('Ngày mới');
    expect(repository.lastConversationId, isNull);
  });

  test('AC-10 a failing getQuota still allows asking', () async {
    repository.quotaResult = () async => throw Exception('mất mạng');
    await controller.loadConsent();

    await controller.loadQuota();

    expect(controller.quota, isNull);
    expect(controller.quotaLine, isNull);
    expect(controller.consent, ConsentState.granted);
    await controller.send('Tủ còn gì?');
    expect(controller.quota?.remaining, 2);
  });

  test('AC-9 a reload unlocks and clears the server message', () async {
    repository.failure = _exceeded;
    await controller.send('Hỏi');
    expect(controller.quotaLine, 'Hết lượt rồi.');
    expect(controller.canSend, isFalse);

    await controller.loadQuota();

    expect(controller.canSend, isTrue);
    expect(controller.quotaLine, 'Còn 3/3 lượt hôm nay');
  });

  test('AC-11 a getQuota result older than an answer is ignored', () async {
    final pending = Completer<QuotaStatus>();
    repository.quotaResult = () => pending.future;
    final loading = controller.loadQuota();

    await controller.send('Tủ còn gì?');
    pending.complete(const QuotaStatus(dailyLimit: 3, remaining: 3));
    await loading;

    expect(controller.quota?.remaining, 2);
  });

  test('AC-6 a zero limit means paused', () async {
    repository.quotaResult = () async =>
        const QuotaStatus(dailyLimit: 0, remaining: 0);

    await controller.loadQuota();

    expect(controller.canSend, isFalse);
    expect(controller.quotaLine, QuotaStatus.pausedMessage);
  });

  testWidgets('AC-9 exhausted quota locks the chat composer', (tester) async {
    repository.quotaResult = () async =>
        const QuotaStatus(dailyLimit: 3, remaining: 0);

    await tester.pumpWidget(
      MaterialApp(
        home: AssistantChatScreen(repository: repository, onGoToFamily: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Bạn đã dùng hết 3 lượt hỏi hôm nay. Lượt mới có từ 0 giờ.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Gửi'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('AC-11 returning to the app reloads the quota', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssistantChatScreen(repository: repository, onGoToFamily: () {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.quotaCalls, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(repository.quotaCalls, 2);
  });
}
