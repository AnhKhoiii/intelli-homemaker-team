import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/consent_status.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/quota_status.dart';
import '../support/assistant_controllers.dart';
import '../support/assistant_chat_harness.dart';

class _Repository extends MockAssistantRepository {
  _Repository({super.consented = true});

  final List<(String?, String)> asked = [];
  int consentCalls = 0;
  int quotaCalls = 0;
  int listCalls = 0;
  AssistantFailure? failure;
  AssistantFailure? loadFailure;
  bool statusFails = false;
  Completer<AssistantAnswer>? pending;
  String reply = 'trả lời';
  String? nextConversationId = 'conv-1';
  List<MealSuggestionView> suggestions = const [];
  bool allergyApplied = false;

  @override
  Future<ConsentStatus> getConsentStatus() async {
    consentCalls++;
    if (statusFails) throw Exception('mất mạng');
    return super.getConsentStatus();
  }

  @override
  Future<QuotaStatus> getQuota() {
    quotaCalls++;
    return super.getQuota();
  }

  @override
  Future<List<ConversationSummary>> listConversations() {
    listCalls++;
    return super.listConversations();
  }

  @override
  Future<ConversationDetail> loadConversation(String id) async {
    final error = loadFailure;
    if (error != null) throw error;
    return super.loadConversation(id);
  }

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    asked.add((conversationId, question));
    final error = failure;
    if (error != null) throw error;
    return pending?.future ??
        Future.value(
          AssistantAnswer(
            text: reply,
            suggestions: suggestions,
            allergyApplied: allergyApplied,
            conversationId: conversationId ?? nextConversationId,
          ),
        );
  }
}

/// Từ chối câu hỏi khi chưa đồng ý, như máy chủ thật.
class _ConsentGatedRepository extends MockAssistantRepository {
  _ConsentGatedRepository() : super(consented: true);

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) {
    if (!consented) {
      throw const AssistantFailure(AssistantFailureKind.consentRequired);
    }
    return super.ask(
      conversationId: conversationId,
      question: question,
      recentRecipeIds: recentRecipeIds,
    );
  }
}

void main() {
  test(
    'AC-6: opens the latest conversation and continues it with its id',
    () async {
      final repository = MockAssistantRepository(consented: true);
      final first = await repository.ask(question: 'Cuộc cũ');
      final latest = await repository.ask(question: 'Hôm nay nấu gì?');

      final controller = assistantControllerFor(repository);
      await controller.open();

      expect(controller.conversationId, latest.conversationId);
      expect(controller.conversationId, isNot(first.conversationId));
      expect(controller.messages.map((m) => m.text).first, 'Hôm nay nấu gì?');
      expect(controller.messages.last.suggestions, isNotEmpty);
      expect(
        controller.messages.last.suggestions.first.missingItems,
        isNotEmpty,
      );

      await controller.send('Còn món nào khác không?');
      expect(controller.conversationId, latest.conversationId);
      expect(controller.messages, hasLength(4));
    },
  );

  test(
    'AC-6: startNew clears conversationId and messages for a new chat',
    () async {
      final repository = _Repository();
      final controller = assistantControllerFor(repository);

      await controller.send('câu đầu');
      expect(controller.conversationId, 'conv-1');
      expect(controller.messages, hasLength(2));

      controller.startNew();
      expect(controller.conversationId, isNull);
      expect(controller.messages, isEmpty);

      repository.nextConversationId = 'conv-2';
      await controller.send('câu mới');
      expect(repository.asked.last, (null, 'câu mới'));
      expect(controller.conversationId, 'conv-2');
    },
  );

  test(
    'recovers from conversationNotFound by dropping id and notifying',
    () async {
      final repository = _Repository();
      final controller = assistantControllerFor(repository);

      await controller.send('một');
      expect(controller.conversationId, 'conv-1');

      repository.failure = const AssistantFailure(
        AssistantFailureKind.conversationNotFound,
        AssistantFailure.conversationNotFoundMessage,
      );
      await controller.send('hai');

      expect(controller.conversationId, isNull);
      expect(controller.messages, isEmpty);
      expect(controller.notice, AssistantFailure.conversationNotFoundMessage);
    },
  );

  test('open with missing conversationId drops id and sets notice', () async {
    final repository = MockAssistantRepository(consented: true);
    final controller = assistantControllerFor(repository);

    await controller.open(conversationId: 'missing-id');

    expect(controller.conversationId, isNull);
    expect(controller.messages, isEmpty);
    expect(controller.notice, AssistantFailure.conversationNotFoundMessage);
  });

  test(
    'open sets notice when loadConversation fails as unavailable',
    () async {
      final repository = _Repository()
        ..loadFailure = const AssistantFailure(
          AssistantFailureKind.unavailable,
        );
      final controller = assistantControllerFor(repository);

      await controller.open(conversationId: 'conv-1');

      expect(controller.notice, AssistantController.loadFailedMessage);
      expect(controller.isLoadingConversation, isFalse);
    },
  );

  test(
    'MockAssistantRepository orders newest first when updatedAt ties',
    () async {
      final fixedTime = DateTime.utc(2026, 12, 7, 10);
      final repository = MockAssistantRepository(
        consented: true,
        now: () => fixedTime,
      );

      final first = await repository.ask(question: 'Cuộc một');
      final second = await repository.ask(question: 'Cuộc hai');

      final list = await repository.listConversations();
      expect(list.first.id, second.conversationId);
      expect(list.last.id, first.conversationId);
    },
  );

  test('AC-6: blocks sending while waiting', () async {
    final repository = _Repository()..pending = Completer<AssistantAnswer>();
    final controller = assistantControllerFor(repository);

    final first = controller.send('một');
    expect(controller.isSending, isTrue);
    expect(await controller.send('hai'), isFalse);
    repository.pending!.complete(
      const AssistantAnswer(text: 'xong', conversationId: 'conv-1'),
    );
    await first;

    expect(repository.asked, hasLength(1));
    expect(controller.conversationId, 'conv-1');
  });

  test(
    'AC-6: drops late reply when startNew runs while ask is in flight',
    () async {
      final repository = _Repository()..pending = Completer<AssistantAnswer>();
      final controller = assistantControllerFor(repository);

      final pendingSend = controller.send('câu cũ');
      expect(controller.isSending, isTrue);

      controller.startNew();
      repository.pending!.complete(
        const AssistantAnswer(
          text: 'trả lời muộn',
          conversationId: 'conv-old',
        ),
      );
      await pendingSend;

      expect(controller.messages, isEmpty);
      expect(controller.conversationId, isNull);
      expect(controller.isSending, isFalse);
    },
  );

  test(
    'AC-6: notifies listeners when a stale reply updates quota to exhausted',
    () async {
      final repository = _Repository()..pending = Completer<AssistantAnswer>();
      final controller = assistantControllerFor(repository);

      final pendingSend = controller.send('câu cũ');
      controller.startNew();

      var notifications = 0;
      controller.addListener(() => notifications++);

      repository.pending!.complete(
        const AssistantAnswer(
          text: 'trả lời muộn',
          conversationId: 'conv-old',
          quota: QuotaStatus(dailyLimit: 20, remaining: 0),
        ),
      );
      await pendingSend;

      expect(controller.quota?.remaining, 0);
      expect(controller.isQuotaBlocked, isTrue);
      expect(notifications, 1);
    },
  );

  test(
    'AC-6: drops late reply when revokeConsent runs while ask is in flight',
    () async {
      final repository = _Repository()..pending = Completer<AssistantAnswer>();
      final controller = assistantControllerFor(repository);

      final pendingSend = controller.send('câu cũ');
      expect(controller.isSending, isTrue);

      await controller.revokeConsent();
      repository.pending!.complete(
        const AssistantAnswer(
          text: 'trả lời muộn',
          conversationId: 'conv-old',
        ),
      );
      await pendingSend;

      expect(controller.messages, isEmpty);
      expect(controller.conversationId, isNull);
      expect(controller.isSending, isFalse);
    },
  );

  test('AC-6: an unavailable failure reloads the quota once', () async {
    final repository = _Repository()
      ..failure = const AssistantFailure(AssistantFailureKind.unavailable);
    final controller = assistantControllerFor(repository);

    await controller.send('hỏi');
    await pumpEventQueue();

    expect(repository.quotaCalls, 1);
    expect(controller.quota, isNotNull);
  });

  test(
    'AC-6: the quota is reloaded even when the user moved to another chat',
    () async {
      final repository = _Repository()..pending = Completer<AssistantAnswer>();
      final controller = assistantControllerFor(repository);

      final sending = controller.send('hỏi chậm');
      await pumpEventQueue();
      controller.startNew();
      repository.pending!.completeError(
        const AssistantFailure(AssistantFailureKind.unavailable),
      );
      await sending;
      await pumpEventQueue();

      expect(repository.quotaCalls, 1);
    },
  );

  test('AC-6: other failures do not reload the quota', () async {
    final repository = _Repository()
      ..failure = const AssistantFailure(AssistantFailureKind.invalidInput);
    final controller = assistantControllerFor(repository);

    await controller.send('hỏi');
    await pumpEventQueue();

    expect(repository.quotaCalls, 0);
  });

  test('AC-6: retry resends the failed question exactly once', () async {
    final repository = _Repository()
      ..failure = const AssistantFailure(AssistantFailureKind.unavailable);
    final controller = assistantControllerFor(repository);
    await controller.send('nấu gì');

    repository.failure = null;
    await controller.retry(controller.messages.single);

    expect(repository.asked.last, (null, 'nấu gì'));
    expect(controller.messages.map((m) => m.text), ['nấu gì', 'trả lời']);
  });

  test('AC-6: returns to the consent card when consent is required', () async {
    final repository = _Repository()
      ..failure = const AssistantFailure(
        AssistantFailureKind.consentRequired,
      );
    final controller = assistantControllerFor(repository);
    await controller.loadConsent();

    await controller.send('hỏi');

    expect(controller.consent, ConsentState.required);
  });

  test(
    'AC-2: consentRequired reloads the recipient so the card names the new one',
    () async {
      final repository = _Repository(consented: true)
        ..failure = const AssistantFailure(
          AssistantFailureKind.consentRequired,
        );
      final controller = assistantControllerFor(repository);
      await controller.loadConsent();
      expect(controller.recipient.kind, AssistantRecipientKind.gemini);

      // Máy chủ đổi sang OpenAI và chưa có đồng ý cho nơi mới.
      repository
        ..consented = false
        ..recipient = const AssistantRecipient(
          id: 'openai',
          kind: AssistantRecipientKind.openai,
        );
      await controller.send('hỏi');
      await pumpEventQueue();

      expect(controller.consent, ConsentState.required);
      expect(controller.recipient.id, 'openai');
    },
  );

  test(
    'AC-3: consent on a stale card writes nothing, shows the new card and a '
    'notice',
    () async {
      final repository = _Repository(consented: false);
      final controller = assistantControllerFor(repository);
      await controller.loadConsent();
      expect(controller.recipient.id, 'gemini');

      repository.recipient = const AssistantRecipient(
        id: 'custom:proxy.example.com',
        kind: AssistantRecipientKind.custom,
        host: 'proxy.example.com',
      );
      final saved = await controller.giveConsent();

      expect(saved, isTrue);
      expect(repository.consented, isFalse);
      expect(controller.consent, ConsentState.required);
      expect(controller.recipient.host, 'proxy.example.com');
      expect(controller.notice, AssistantFailure.recipientChangedMessage);

      expect(await controller.giveConsent(), isTrue);
      expect(repository.consented, isTrue);
      expect(controller.consent, ConsentState.granted);
    },
  );

  testWidgets(
    'AC-2: a question rejected for consent can be sent again after consenting',
    (tester) async {
      final repository = _Repository();
      await AssistantChatHarness(repository: repository).pump(tester);

      repository
        ..consented = false
        ..failure = const AssistantFailure(
          AssistantFailureKind.consentRequired,
        );
      await tester.enterText(find.byType(TextField), 'Tủ còn gì?');
      await tester.pump();
      await tester.tap(find.byTooltip('Gửi'));
      await tester.pumpAndSettle();
      expect(find.text('Đồng ý'), findsOneWidget);

      repository.failure = null;
      await tester.ensureVisible(find.text('Đồng ý'));
      await tester.tap(find.text('Đồng ý'));
      await tester.pumpAndSettle();

      expect(find.text('Tủ còn gì?'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(repository.asked, [(null, 'Tủ còn gì?'), (null, 'Tủ còn gì?')]);
      expect(find.text('trả lời'), findsOneWidget);
    },
  );

  for (final deleted in [false, true]) {
    test(
      'AC-2: a rejected question stays in its own conversation'
      '${deleted ? ', or a new one when that was deleted' : ''}',
      () async {
        final repository = _ConsentGatedRepository();
        final older = (await repository.ask(
          question: 'Cuộc cũ',
        )).conversationId!;
        await repository.ask(question: 'Cuộc mới hơn');
        final controller = assistantControllerFor(repository);
        await controller.loadConsent();
        await controller.open(conversationId: older);

        repository.consented = false;
        await controller.send('Câu bị từ chối');
        expect(controller.consent, ConsentState.required);
        if (deleted) await repository.deleteConversation(older);

        await controller.giveConsent();
        await controller.resumeAfterConsent();

        expect(controller.conversationId, deleted ? isNull : older);
        expect(controller.messages.map((m) => m.text), [
          if (!deleted) ...['Cuộc cũ', anything],
          'Câu bị từ chối',
        ]);
        await controller.retry(controller.messages.last);
        expect(controller.messages.last.role, ChatRole.assistant);
        expect(
          controller.messages.where((m) => m.text == 'Câu bị từ chối'),
          hasLength(1),
        );
      },
    );
  }

  test('rejects empty and over long questions', () async {
    final repository = _Repository();
    final controller = assistantControllerFor(repository);

    expect(await controller.send('   '), isFalse);
    expect(await controller.send('a' * 501), isFalse);
    expect(repository.asked, isEmpty);
  });

  test('a failed status check does not ask for consent', () async {
    final controller = assistantControllerFor(
      _Repository()..statusFails = true,
    );

    await controller.loadConsent();

    expect(controller.consent, ConsentState.loadFailed);
  });

  testWidgets('asks for consent, answers, then revokes', (tester) async {
    final repository = _Repository(consented: false);
    await tester.pumpWidget(
      MaterialApp(
        home: buildAssistantChat(repository: repository, onGoToFamily: () {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cho phép trợ lý đọc tủ lạnh?'), findsOneWidget);
    expect(find.textContaining('30 ngày'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.ensureVisible(find.text('Đồng ý'));
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tủ còn gì?');
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('trả lời'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ngừng chia sẻ dữ liệu với AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ngừng chia sẻ'));
    await tester.pumpAndSettle();
    expect(find.text('Cho phép trợ lý đọc tủ lạnh?'), findsOneWidget);
    expect(repository.consented, isFalse);
  });

  testWidgets('without a family it guides the user and calls nothing', (
    tester,
  ) async {
    final repository = _Repository()
      ..hasActiveFamily = false
      ..statusFails = true;
    await tester.pumpWidget(
      MaterialApp(
        home: buildAssistantChat(repository: repository, onGoToFamily: () {}),
      ),
    );
    await tester.pump();

    expect(find.text('Về trang Gia đình'), findsOneWidget);
    expect(repository.asked, isEmpty);
    expect(repository.consentCalls, 0);
    expect(repository.quotaCalls, 0);
    expect(repository.listCalls, 0);
  });

  testWidgets(
    'AppBar actions have accessible labels and 48dp touch targets',
    (
      tester,
    ) async {
      final repository = _Repository(consented: true);
      await tester.pumpWidget(
        MaterialApp(
          home: buildAssistantChat(
            repository: repository,
            onGoToFamily: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final historyButton = find.byTooltip('Lịch sử trò chuyện');
      expect(historyButton, findsOneWidget);
      expect(tester.getSize(historyButton).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(historyButton).height, greaterThanOrEqualTo(48));

      final menuButton = find.byTooltip('Tùy chọn khác');
      expect(menuButton, findsOneWidget);
      expect(tester.getSize(menuButton).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(menuButton).height, greaterThanOrEqualTo(48));
    },
  );
}
