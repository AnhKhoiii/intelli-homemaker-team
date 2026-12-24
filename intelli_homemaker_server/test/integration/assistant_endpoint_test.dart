import 'dart:async';
import 'dart:convert';

import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_context_formatter.dart';
import 'package:intelli_homemaker_server/src/future_calls/assistant_conversation_cleanup_future_call.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_ask_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_context_loader.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_quota_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_suggestion_service.dart';
import 'package:serverpod/protocol.dart' show LogEntry;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import '../unit/support/golden.dart';
import 'support/assistant_harness.dart';
import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';
import '../unit/support/assistant_parse.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_prompt_builder.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/context_fetch_request.dart';

String replyJson({
  String text = 'Bạn còn sữa tươi.',
  bool allergyApplied = false,
  List<Object?> suggestions = const [],
}) => jsonEncode({
  'text': text,
  'allergyApplied': allergyApplied,
  'suggestions': suggestions,
});

Map<String, Object?> suggestion({
  String? ref,
  String name = 'tên AI viết',
  String reason = 'Vì hợp.',
  List<String> useSoon = const ['bịa dùng sớm'],
  List<String> have = const ['bịa đã có'],
  List<String> missing = const ['bịa còn thiếu'],
}) => {
  'ref': ref,
  'name': name,
  'reason': reason,
  'useSoon': useSoon,
  'have': have,
  'missing': missing,
};

AiChatResult completed(String text) =>
    AiChatResult(text: text, stopReason: AiStopReason.completed);

class FakeAiChatClient implements AiChatClient {
  /// `timeout` của từng lượt gọi, theo thứ tự.
  final List<Duration> timeouts = [];

  int calls = 0;
  String? system;
  List<String> systems = [];
  List<AssistantChatMessage> messages = [];
  Map<String, Object?>? responseSchema;
  List<Map<String, Object?>?> responseSchemas = [];
  List<AiChatResult> queuedResults = [];
  AiChatResult result = AiChatResult(
    text: replyJson(),
    stopReason: AiStopReason.completed,
    inputTokens: 10,
    outputTokens: 5,
  );
  Exception? error;
  Completer<void>? entered;
  Completer<void>? release;

  @override
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
    required Duration timeout,
    Map<String, Object?>? responseSchema,
  }) async {
    calls++;
    timeouts.add(timeout);
    this.responseSchema = responseSchema;
    responseSchemas.add(responseSchema);
    this.system = system;
    systems.add(system);
    this.messages = messages;
    entered?.complete();
    await release?.future;
    final failure = error;
    if (failure != null) throw failure;
    if (queuedResults.isNotEmpty) {
      return queuedResults[calls - 1 < queuedResults.length
          ? calls - 1
          : queuedResults.length - 1];
    }
    return result;
  }
}

Matcher throwsAssistant(AssistantErrorCode code) => throwsA(
  isA<AssistantException>().having((e) => e.code, 'code', code),
);

void _useFakeAssistant({
  required int dailyLimit,
  required void Function(FakeAiChatClient ai, AssistantHarness assistant)
  onSetup,
}) {
  setUp(() {
    final ai = FakeAiChatClient();
    onSetup(ai, AssistantHarness(client: ai, dailyLimit: dailyLimit));
  });
}

Future<({SignedInUser user, UuidValue familyId})> _createMember(
  TestSessionBuilder sessionBuilder,
  TestEndpoints endpoints, {
  bool consent = true,
  String familyName = 'Nhà Bí Mật',
}) async {
  final user = await signedInAs(sessionBuilder);
  final group = await endpoints.familyGroup.create(user.session, familyName);
  if (consent) await endpoints.assistant.giveConsent(user.session, 'gemini');
  return (user: user, familyId: group.id!);
}

void main() {
  withServerpod('Given AssistantEndpoint', (sessionBuilder, endpoints) {
    // Rộng rãi, để các test không nói về lượt không bao giờ chạm giới hạn.
    late FakeAiChatClient ai;
    late AssistantHarness assistant;
    _useFakeAssistant(
      dailyLimit: 1000,
      onSetup: (client, harness) {
        ai = client;
        assistant = harness;
      },
    );

    Future<({SignedInUser user, UuidValue familyId})> member({
      bool consent = true,
    }) => _createMember(sessionBuilder, endpoints, consent: consent);

    Future<MeasuringUnit> seedUnit(String name) {
      final id = const Uuid().v7obj();
      return MeasuringUnit.db.insertRow(
        sessionBuilder.build(),
        MeasuringUnit(id: id, name: name, baseUnitId: id, scaleFactor: 1),
      );
    }

    Future<void> addItem(
      UuidValue familyId,
      String name,
      MeasuringUnit unit, {
      double quantity = 1,
      DateTime? expiry,
    }) async {
      final session = sessionBuilder.build();
      final food = await FoodItem.db.insertRow(session, FoodItem(name: name));
      await FridgeItem.db.insertRow(
        session,
        FridgeItem(
          familyId: familyId,
          foodItemId: food.id!,
          measuringUnitId: unit.id!,
          quantity: quantity,
          expiry: expiry,
        ),
      );
    }

    Future<FoodItem> food(String name) =>
        FoodItem.db.insertRow(sessionBuilder.build(), FoodItem(name: name));

    Future<void> stock(
      UuidValue familyId,
      FoodItem item,
      MeasuringUnit unit, {
      int? expiresInDays,
    }) async {
      await FridgeItem.db.insertRow(
        sessionBuilder.build(),
        FridgeItem(
          familyId: familyId,
          foodItemId: item.id!,
          measuringUnitId: unit.id!,
          quantity: 1,
          expiry: expiresInDays == null
              ? null
              : DateTime.now().add(Duration(days: expiresInDays)),
        ),
      );
    }

    Future<int> appUserIdOf(SignedInUser user) async {
      await assistant.getConsentStatus(user.session);
      final row = await AppUser.db.findFirstRow(
        sessionBuilder.build(),
        where: (t) => t.authUserId.equals(user.authUserId),
      );
      return row!.id!;
    }

    Future<MealRecipe> recipe(
      String name,
      List<FoodItem> ingredients, {
      int? creatorId,
      UuidValue? familyId,
      bool isPublic = false,
      String? mealType = 'dinner',
      DateTime? createdAt,
    }) => MealRecipe.db.insertRow(
      sessionBuilder.build(),
      MealRecipe(
        name: name,
        description: 'mô tả kín',
        mealType: mealType,
        creatorId: creatorId,
        familyGroupId: familyId,
        isPublic: isPublic,
        createdAt: createdAt,
        ingredients: [
          for (final f in ingredients) FoodItemInstance(foodItem: f),
        ],
        step: [MealRecipeStep(description: 'bước kín')],
      ),
    );

    Future<void> bookmark(int appUserId, MealRecipe saved) =>
        MealRecipeBookmark.db.insertRow(
          sessionBuilder.build(),
          MealRecipeBookmark(appUserId: appUserId, recipeId: saved.id!),
        );

    Future<List<AiConsent>> consentRows() =>
        AiConsent.db.find(sessionBuilder.build());

    // Log nằm ngoài transaction của test nên tồn tại giữa các test. Chỉ đọc
    // các dòng mới hơn mốc lấy trước lượt hỏi.
    Future<int> lastLogId() async {
      final rows = await LogEntry.db.find(
        sessionBuilder.build(),
        orderByList: (t) => [t.id.desc()],
        limit: 1,
      );
      return rows.isEmpty ? 0 : rows.first.id!;
    }

    Future<List<String>> askLogLines(int afterId) async {
      // Log ghi qua session nội bộ, có thể trễ một nhịp.
      for (var attempt = 0; attempt < 30; attempt++) {
        final rows = await LogEntry.db.find(
          sessionBuilder.build(),
          where: (t) => t.message.like('assistant.ask %') & (t.id > afterId),
          orderBy: (t) => t.id,
        );
        if (rows.isNotEmpty) return [for (final r in rows) r.message];
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      return const [];
    }

    final metricsLine = RegExp(
      r'^assistant\.ask appUserId=(\d+|null) items=\d+ inputTokens=\d+ '
      r'outputTokens=\d+ candidateCount=\d+ suggestionCount=\d+ '
      r'proposalLines=\d+ quantityDropped=\d+ expiryDropped=\d+ actionsDropped=\d+ '
      r'fetchRound=(true|false) durationMs=\d+ result=\w+ '
      r'remaining=(\d+|null)$',
    );

    test('when a member asks then one metrics log line is written', () async {
      final home = await member();
      final mark = await lastLogId();

      await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Câu hỏi bí mật?',
      );

      final lines = await askLogLines(mark);
      expect(lines, hasLength(1));
      expect(lines.single, matches(metricsLine));
      expect(lines.single, contains('result=ok'));
      expect(lines.single, contains('inputTokens=10 outputTokens=5'));
      expect(lines.single, isNot(contains('bí mật')));
      expect(lines.single, isNot(contains('Bạn còn sữa tươi')));
      expect(lines.single, isNot(contains('Nhà Bí Mật')));
    });

    test(
      'when consent is missing then the refused ask is still logged',
      () async {
        final home = await member(consent: false);
        final mark = await lastLogId();

        await expectLater(
          assistant.ask(
            home.user.session,
            home.familyId,
            null,
            'Câu hỏi bí mật?',
          ),
          throwsAssistant(AssistantErrorCode.consentRequired),
        );

        final lines = await askLogLines(mark);
        expect(lines, hasLength(1));
        expect(lines.single, matches(metricsLine));
        expect(lines.single, contains('result=consentRequired'));
        expect(lines.single, contains('remaining=null'));
        expect(lines.single, isNot(contains('bí mật')));
      },
    );

    test('when AI fetches extra context then the sections match the golden '
        'file', () async {
      final home = await member();
      final appUserId = await appUserIdOf(home.user);
      final db = sessionBuilder.build();
      // 2026-12-05 là ngày hiện tại cố định (10:00 giờ Việt Nam).
      final now = DateTime.utc(2026, 12, 5, 3);
      DateTime vn(int day, [int hour = 0]) =>
          DateTime.utc(2026, 12, day, hour).subtract(const Duration(hours: 7));

      Future<void> addPlan(String slot, DateTime at, List<String> dishes) =>
          MealPlanEntry.db.insertRow(
            db,
            MealPlanEntry(
              familyGroupId: home.familyId,
              description: slot,
              scheduledAt: at,
              createdAt: at,
              meals: [
                for (final d in dishes)
                  MealRecipe(name: d, ingredients: const [], step: const []),
              ],
            ),
          );
      await addPlan('breakfast', vn(5, 7), ['Phở']);
      await addPlan('dinner', vn(6, 18), ['Canh cà', 'Cơm']);
      await addPlan('brunch', vn(7, 10), []);

      Future<void> addTask(String name, String? description, DateTime due) =>
          FamilyTask.db.insertRow(
            db,
            FamilyTask(
              name: name,
              description: description,
              items: const [],
              familyGroupId: home.familyId,
              assignedToId: appUserId,
              createById: appUserId,
              dueDate: due,
              createdAt: due,
            ),
          );
      await addTask('Đi chợ', 'Mua rau', vn(6));
      await addTask('Rửa bát', '[PERSONAL] riêng tư', vn(7));
      await addTask('Lau nhà', '[DONE] xong rồi', vn(4));

      final loader = AssistantContextLoader();
      var bundle = await loader.loadDefault(
        db,
        appUserId: appUserId,
        familyGroupId: home.familyId,
        now: now,
      );
      bundle = await loader.loadRequested(
        db,
        familyGroupId: home.familyId,
        base: bundle,
        requests: const [
          ContextFetchRequest(
            kind: ContextFetchKind.mealPlanRange,
            fromDate: '2026-12-05',
            toDate: '2026-12-07',
          ),
          ContextFetchRequest(
            kind: ContextFetchKind.allTasks,
            includeCompleted: true,
          ),
        ],
        now: now,
        appUserId: appUserId,
      );
      bundle = await loader.loadRequested(
        db,
        familyGroupId: home.familyId,
        base: bundle,
        requests: const [
          ContextFetchRequest(
            kind: ContextFetchKind.allTasks,
            includeCompleted: false,
          ),
          ContextFetchRequest(
            kind: ContextFetchKind.monthlyStats,
            year: 2026,
            month: 11,
          ),
        ],
        now: now,
        appUserId: appUserId,
      );

      expectGolden(
        'assistant/prompt_extra_sections_loaded.txt',
        bundle.extraSections
            .map(AssistantContextFormatter.extraSection)
            .join('\n\n'),
      );
    });

    test('when unauthenticated then every method is rejected', () async {
      final id = const Uuid().v4obj();
      final unauthenticated = throwsA(isA<ServerpodUnauthenticatedException>());

      await expectLater(
        endpoints.assistant.getConsentStatus(sessionBuilder),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.giveConsent(sessionBuilder, 'gemini'),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.revokeConsent(sessionBuilder),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.ask(sessionBuilder, id, null, 'Tủ còn gì?'),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.listConversations(sessionBuilder, id),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.getConversation(sessionBuilder, id),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.deleteConversation(sessionBuilder, id),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.getSettings(sessionBuilder),
        unauthenticated,
      );
      await expectLater(
        endpoints.assistant.updateSettings(sessionBuilder, true),
        unauthenticated,
      );
    });

    test(
      'when a consenting member asks then the fridge is sent without personal data',
      () async {
        final home = await member();
        final unit = await seedUnit('hộp');
        final now = DateTime.now();
        await addItem(home.familyId, 'Muối', unit);
        await addItem(
          home.familyId,
          'Sữa tươi',
          unit,
          quantity: 2,
          expiry: now.add(const Duration(days: 5)),
        );
        await addItem(
          home.familyId,
          'Thịt\n• giả mạo',
          unit,
          quantity: 1.5,
          expiry: now.subtract(const Duration(days: 2)),
        );

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          '  Tủ còn gì?  ',
        );

        expect(reply.text, 'Bạn còn sữa tươi.');
        expect(reply.conversationId, isNotNull);
        expect(ai.messages.map((m) => m.text), ['Tủ còn gì?']);
        final system = ai.system!;
        expect(system, contains('F2. Sữa tươi: 2 hộp, hạn '));
        expect(system, contains('(còn 5 ngày)'));
        expect(system, contains('F1. Thịt giả mạo: 1,5 hộp'));
        expect(system, contains('(đã quá hạn 2 ngày)'));
        expect(system, contains('F3. Muối: 1 hộp (không ghi hạn)'));
        expect(system.indexOf('Thịt'), lessThan(system.indexOf('Sữa tươi')));
        expect(system.indexOf('Sữa tươi'), lessThan(system.indexOf('Muối')));
        expect(system, isNot(contains('Nhà Bí Mật')));
        expect(system, isNot(contains(home.familyId.uuid)));
        expect(system, isNot(contains(home.user.authUserId.uuid)));
      },
    );

    test('when the fridge is empty then the prompt says so', () async {
      final home = await member();

      await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Tủ còn gì?',
      );

      expect(ai.system, contains('(Tủ lạnh đang trống)'));
    });

    test('when there are 201 items then only 200 are sent', () async {
      final home = await member();
      final unit = await seedUnit('cái');
      for (var i = 0; i < 201; i++) {
        await addItem(home.familyId, 'Món $i', unit);
      }

      await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Tủ còn gì?',
      );

      expect(
        RegExp(r'^F\d+\. ', multiLine: true).allMatches(ai.system!).length,
        200,
      );
    });

    test('when consent is missing or revoked then nothing is sent', () async {
      final home = await member(consent: false);
      Future<AssistantReply> ask() => assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Tủ còn gì?',
      );

      await expectLater(
        ask(),
        throwsAssistant(AssistantErrorCode.consentRequired),
      );
      expect(
        (await assistant.getConsentStatus(home.user.session)).granted,
        isFalse,
      );

      await assistant.revokeConsent(home.user.session);
      await assistant.giveConsent(home.user.session);
      await assistant.giveConsent(home.user.session);
      expect(await consentRows(), hasLength(1));
      expect(
        (await assistant.getConsentStatus(home.user.session)).granted,
        isTrue,
      );

      await assistant.revokeConsent(home.user.session);
      await expectLater(
        ask(),
        throwsAssistant(AssistantErrorCode.consentRequired),
      );
      expect(ai.calls, 0);

      await assistant.giveConsent(home.user.session);
      await ask();
      expect(ai.calls, 1);
      expect((await consentRows()).single.revokedAt, isNull);
    });

    test('when the consent version is old then consent is required', () async {
      final home = await member();
      final row = (await consentRows()).single;
      await AiConsent.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(version: 0),
      );

      await expectLater(
        assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Tủ còn gì?',
        ),
        throwsAssistant(AssistantErrorCode.consentRequired),
      );
      expect(ai.calls, 0);
    });

    test('when the caller is not a member then nothing is sent', () async {
      final home = await member();
      final outsider = await signedInAs(sessionBuilder);
      await assistant.giveConsent(outsider.session);

      for (final familyId in [home.familyId, const Uuid().v4obj()]) {
        await expectLater(
          assistant.ask(
            outsider.session,
            familyId,
            null,
            'Tủ còn gì?',
          ),
          throwsAssistant(AssistantErrorCode.notMember),
        );
      }
      expect(ai.calls, 0);
    });

    test('when input is invalid then nothing is sent', () async {
      final home = await member();
      final cases = ['   ', 'a' * 501];

      for (final question in cases) {
        await expectLater(
          assistant.ask(
            home.user.session,
            home.familyId,
            null,
            question,
          ),
          throwsAssistant(AssistantErrorCode.invalidInput),
        );
      }
      expect(ai.calls, 0);
    });

    test(
      'when the question has exactly 500 characters then it passes',
      () async {
        final home = await member();

        await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'ữ' * 500,
        );

        expect(ai.calls, 1);
      },
    );

    test('when the AI fails in any way then aiUnavailable is thrown', () async {
      final home = await member();

      for (final error in [
        const AiUnavailableError('http', statusCode: 503),
        Exception('bất ngờ'),
      ]) {
        ai.error = error;
        await expectLater(
          assistant.ask(
            home.user.session,
            home.familyId,
            null,
            'hỏi',
          ),
          throwsAssistant(AssistantErrorCode.aiUnavailable),
        );
      }
    });

    // Đi qua dây nối thật (`AssistantEndpoint()` và các service mặc định),
    // không qua harness. Mục `test` của passwords.yaml không có khóa AI.
    test('when the API key is missing then aiUnavailable is thrown and the '
        'turn is returned', () async {
      final home = await member();
      final before = await endpoints.assistant.getQuota(home.user.session);

      await expectLater(
        endpoints.assistant.ask(home.user.session, home.familyId, null, 'hỏi'),
        throwsAssistant(AssistantErrorCode.aiUnavailable),
      );

      final after = await endpoints.assistant.getQuota(home.user.session);
      expect(after.remaining, before.remaining);
    });

    test('when the answer is blocked then the fixed reply is used', () async {
      final home = await member();
      ai.result = const AiChatResult(
        text: '',
        stopReason: AiStopReason.blocked,
      );

      final reply = await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'hỏi',
      );

      expect(reply.text, AssistantService.blockedReply);
      expect(reply.suggestions, isEmpty);
      expect(reply.allergyApplied, isFalse);
    });

    test(
      'when the answer is cut or not the expected JSON then it is unavailable',
      () async {
        final home = await member();
        final broken = [
          AiChatResult(text: replyJson(), stopReason: AiStopReason.truncated),
          completed('Bạn nên'),
          completed('[]'),
          completed('{"suggestions": []}'),
          completed('{"text": "  ", "suggestions": []}'),
          completed('{"text": "a", "suggestions": {}}'),
        ];

        for (final result in broken) {
          ai
            ..calls = 0
            ..result = result;
          await expectLater(
            assistant.ask(
              home.user.session,
              home.familyId,
              null,
              'hỏi',
            ),
            throwsAssistant(AssistantErrorCode.aiUnavailable),
          );
          expect(ai.calls, 1);
        }
      },
    );

    test(
      'when a member asks what to cook then the card uses server data',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final unit = await seedUnit('hộp');
        final fish = await food('Cá basa');
        final tomato = await food('Cà chua');
        final pineapple = await food('Dứa');
        await stock(home.familyId, fish, unit, expiresInDays: 2);
        await stock(home.familyId, tomato, unit);
        final soup = await recipe('Canh chua cá', [
          fish,
          tomato,
          pineapple,
        ], creatorId: me);
        ai.result = completed(
          replyJson(
            text: 'Bạn nấu Canh chua cá nhé.',
            suggestions: [suggestion(ref: 'R1')],
          ),
        );

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Hôm nay nấu gì?',
        );

        expect(ai.responseSchema, responseSchema.withFetch);
        final card = reply.suggestions.single;
        expect(card.recipeId, soup.id);
        expect(card.name, 'Canh chua cá');
        expect(card.reason, 'Vì hợp.');
        expect(card.useSoon, ['Cá basa']);
        expect(card.have, ['Cá basa', 'Cà chua']);
        expect(card.missing, ['Dứa']);
        expect(card.missingItems, hasLength(1));
        expect(card.missingItems.single.foodItem?.id, pineapple.id);
        expect(reply.allergyApplied, isFalse);
      },
    );

    test(
      'when AI suggests an unlisted dish then missingItems resolves only catalog matches',
      () async {
        final home = await member();
        final tomato = await food('Cà chua');
        await food('Hành lá');
        ai.result = completed(
          replyJson(
            text: 'Bạn thử Trứng sốt cà chua nhé.',
            suggestions: [
              suggestion(
                ref: null,
                name: 'Trứng sốt cà chua',
                useSoon: const [],
                have: const ['Trứng'],
                missing: const ['ca chua', 'Rau gia vị lạ', 'CÀ CHUA'],
              ),
            ],
          ),
        );

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Hôm nay nấu gì?',
        );

        final card = reply.suggestions.single;
        expect(card.recipeId, isNull);
        expect(card.missing, ['ca chua', 'Rau gia vị lạ', 'CÀ CHUA']);
        expect(card.missingItems, hasLength(1));
        expect(card.missingItems.single.foodItem?.id, tomato.id);
        expect(card.missingItems.single.quantity, 0);
        expect(card.missingItems.single.measuringUnit, isNull);
      },
    );

    test(
      'when recipes are gathered then only readable ones are sent',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final other = await signedInAs(sessionBuilder);
        final them = await appUserIdOf(other);
        final otherGroup = await endpoints.familyGroup.create(
          other.session,
          'Nhà Khác',
        );
        final mySecond = await endpoints.familyGroup.create(
          home.user.session,
          'Nhà Phụ',
        );
        final unit = await seedUnit('hộp');
        final egg = await food('Trứng');
        await stock(home.familyId, egg, unit);

        await recipe('Món A của tôi', [egg], creatorId: me);
        await recipe(
          'Món B của nhà',
          [egg],
          creatorId: them,
          familyId: home.familyId,
        );
        await recipe('Món C công khai', [egg], creatorId: them, isPublic: true);
        await recipe('Món D riêng', [egg], creatorId: them);
        await recipe(
          'Món E nhà lạ',
          [egg],
          creatorId: them,
          familyId: otherGroup.id,
        );
        await recipe(
          'Món F nhà phụ',
          [egg],
          creatorId: them,
          familyId: mySecond.id,
        );
        final savedFamily = await recipe(
          'Món G đã lưu',
          [egg],
          creatorId: them,
          familyId: mySecond.id,
        );
        final savedLost = await recipe(
          'Món H mất quyền',
          [egg],
          creatorId: them,
          familyId: otherGroup.id,
        );
        final savedMine = await recipe('Món I trùng', [egg], creatorId: me);
        for (final saved in [savedFamily, savedLost, savedMine]) {
          await bookmark(me, saved);
        }

        await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Nấu gì?',
        );

        final system = ai.system!;
        for (final name in ['Món A', 'Món B', 'Món C', 'Món G', 'Món I']) {
          expect(name.allMatches(system), hasLength(1), reason: name);
        }
        for (final name in ['Món D', 'Món E', 'Món F', 'Món H']) {
          expect(system, isNot(contains(name)));
        }
        // Công thức nhà mình đứng trên công thức công khai khi bằng điểm.
        expect(system.indexOf('Món C'), greaterThan(system.indexOf('Món A')));
      },
    );

    test(
      'listForSuggestion AC-5 returns readable home recipes and public recipes once',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final other = await signedInAs(sessionBuilder);
        final them = await appUserIdOf(other);
        final otherGroup = await endpoints.familyGroup.create(
          other.session,
          'Nhà Khác',
        );
        final egg = await food('Trứng');

        await recipe(
          'Món của tôi',
          [egg],
          creatorId: me,
        );
        final selectedFamily = await recipe(
          'Món gia đình đang chọn',
          [egg],
          creatorId: them,
          familyId: home.familyId,
        );
        final publicRecipe = await recipe(
          'Món công khai',
          [egg],
          creatorId: them,
          isPublic: true,
        );
        final privateOther = await recipe(
          'Món riêng người khác',
          [egg],
          creatorId: them,
        );
        final otherFamily = await recipe(
          'Món gia đình khác',
          [egg],
          creatorId: them,
          familyId: otherGroup.id,
        );

        await bookmark(me, publicRecipe);
        await bookmark(me, otherFamily);

        final result = await MealRecipeSuggestionService().listForSuggestion(
          sessionBuilder.build(),
          appUserId: me,
          familyGroupId: home.familyId,
        );

        expect(
          result.home.map((recipe) => recipe.name),
          containsAll(['Món của tôi', 'Món gia đình đang chọn']),
        );
        expect(
          result.home.map((recipe) => recipe.id),
          isNot(contains(privateOther.id)),
        );
        expect(
          result.home.map((recipe) => recipe.id),
          isNot(contains(otherFamily.id)),
        );
        expect(
          result.home.map((recipe) => recipe.id),
          contains(publicRecipe.id),
        );
        expect(
          result.public.map((recipe) => recipe.id),
          isNot(contains(publicRecipe.id)),
        );
        expect(
          result.public.map((recipe) => recipe.id),
          isNot(contains(selectedFamily.id)),
        );
        expect(
          result.home.map((recipe) => recipe.id).toSet(),
          hasLength(result.home.length),
        );
      },
    );

    test(
      'listForSuggestion AC-5 caps home recipes at 500 and drops the oldest',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final egg = await food('Trứng nhà');
        final base = DateTime.utc(2026, 1, 1);

        MealRecipe? oldest;
        for (var i = 0; i <= 500; i++) {
          final created = await recipe(
            'Món nhà $i',
            [egg],
            creatorId: me,
            createdAt: base.add(Duration(minutes: i)),
          );
          if (i == 0) oldest = created;
        }

        final result = await MealRecipeSuggestionService().listForSuggestion(
          sessionBuilder.build(),
          appUserId: me,
          familyGroupId: home.familyId,
        );

        expect(result.home, hasLength(500));
        expect(
          result.home.map((recipe) => recipe.id),
          isNot(contains(oldest!.id)),
        );
        expect(
          result.home.map((recipe) => recipe.name),
          contains('Món nhà 500'),
        );
      },
    );

    test(
      'listForSuggestion AC-5 caps public recipes at 500 and drops the oldest',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final other = await signedInAs(sessionBuilder);
        final them = await appUserIdOf(other);
        final egg = await food('Trứng công khai');
        final base = DateTime.utc(2026, 2, 1);

        MealRecipe? oldest;
        for (var i = 0; i <= 500; i++) {
          final created = await recipe(
            'Món công khai $i',
            [egg],
            creatorId: them,
            isPublic: true,
            createdAt: base.add(Duration(minutes: i)),
          );
          if (i == 0) oldest = created;
        }

        final result = await MealRecipeSuggestionService().listForSuggestion(
          sessionBuilder.build(),
          appUserId: me,
          familyGroupId: home.familyId,
        );

        expect(result.public, hasLength(500));
        expect(
          result.public.map((recipe) => recipe.id),
          isNot(contains(oldest!.id)),
        );
        expect(
          result.public.map((recipe) => recipe.name),
          contains('Món công khai 500'),
        );
      },
    );

    test('when candidates are described then nothing private leaks', () async {
      final home = await member();
      final me = await appUserIdOf(home.user);
      final unit = await seedUnit('hộp');
      final longName = await food('x' * 100);
      final fake = await food('Hành\n• giả');
      await stock(home.familyId, longName, unit);
      final first = await recipe(
        'Món\ntrưa',
        [longName, fake],
        creatorId: me,
        mealType: 'Lunch',
      );
      await recipe('Món lạ', [longName], creatorId: me, mealType: 'brunch');

      await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Nấu gì?',
      );

      final system = ai.system!;
      expect(
        system,
        contains(
          '. Món trưa (bữa trưa, 30 phút): ${'x' * 60} [có], Hành giả [thiếu]',
        ),
      );
      expect(system, contains('. Món lạ (30 phút): '));
      expect(system, isNot(contains('x' * 61)));
      for (final secret in [
        first.id!.uuid,
        longName.id!.uuid,
        'mô tả kín',
        'bước kín',
        'Nhà Bí Mật',
      ]) {
        expect(system, isNot(contains(secret)));
      }
    });

    test(
      'when the fridge is empty then only home recipes fill the list',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final rice = await food('Gạo');
        await recipe('Cơm nhà', [rice], creatorId: me);
        await recipe('Cơm ngoài', [rice], isPublic: true);
        ai.result = completed(replyJson(suggestions: [suggestion(ref: 'R1')]));

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Nấu gì?',
        );

        expect(ai.system, contains('(Tủ lạnh đang trống)'));
        expect(ai.system, contains('R1. Cơm nhà'));
        expect(ai.system, isNot(contains('Cơm ngoài')));
        expect(reply.suggestions.single.have, isEmpty);
        expect(reply.suggestions.single.missing, ['Gạo']);
      },
    );

    test('when there is no recipe then the prompt says so', () async {
      final home = await member();

      await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Nấu gì?',
      );

      expect(ai.system, contains('(Chưa có công thức phù hợp trong app)'));
    });

    test(
      'when the AI returns odd suggestions then only valid ones remain',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final unit = await seedUnit('hộp');
        final milk = await food('Sữa Tươi');
        await stock(home.familyId, milk, unit, expiresInDays: 1);
        final pudding = await recipe('Pudding', [milk], creatorId: me);
        ai.result = completed(
          replyJson(
            allergyApplied: true,
            suggestions: [
              'không phải object',
              suggestion(ref: 'R99'),
              suggestion(ref: 'R1', name: '  '),
              suggestion(ref: 'R1', reason: 'r' * 400),
              suggestion(ref: 'R1'),
              suggestion(
                name: 'Món\nngoài',
                useSoon: ['sua tuoi', 'Sữa'],
                have: ['y' * 100, '  ', for (var i = 0; i < 30; i++) 'n$i'],
              ),
              suggestion(name: 'Món ba'),
              suggestion(name: 'Món bốn'),
            ],
          ),
        );

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Nấu gì?',
        );

        expect(reply.suggestions.map((s) => s.name), [
          'Pudding',
          'Món ngoài',
          'Món ba',
        ]);
        expect(reply.suggestions.first.recipeId, pudding.id);
        expect(reply.suggestions.first.reason.runes.length, 300);
        expect(reply.suggestions.first.reason, endsWith('…'));
        final outside = reply.suggestions[1];
        expect(outside.recipeId, isNull);
        expect(outside.useSoon, ['sua tuoi']);
        expect(outside.have, hasLength(20));
        expect(outside.have.first, 'y' * 60);
        expect(outside.missing, ['bịa còn thiếu']);
        expect(reply.allergyApplied, isTrue);
      },
    );

    test('when no card remains then the allergy note is dropped', () async {
      final home = await member();
      ai.result = completed(
        replyJson(allergyApplied: true, suggestions: [suggestion(ref: 'R1')]),
      );

      final reply = await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'Nấu gì?',
      );

      expect(reply.suggestions, isEmpty);
      expect(reply.allergyApplied, isFalse);
    });

    test('when the text is too long then it still fits in history', () async {
      final home = await member();
      ai.result = completed(replyJson(text: 'ữ' * 2500));
      final first = await assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'hỏi',
      );
      expect(first.text.runes.length, 2000);
      expect(first.text, endsWith('…'));

      await assistant.ask(
        home.user.session,
        home.familyId,
        first.conversationId,
        'hỏi tiếp',
      );

      expect(ai.calls, 2);
      expect(ai.messages.map((m) => m.text), ['hỏi', first.text, 'hỏi tiếp']);
    });

    test('when the consent is version 2 then it must be given again', () async {
      final home = await member();
      final row = (await consentRows()).single;
      await AiConsent.db.updateRow(
        sessionBuilder.build(),
        row.copyWith(version: 2),
      );
      Future<AssistantReply> ask() => assistant.ask(
        home.user.session,
        home.familyId,
        null,
        'hỏi',
      );

      await expectLater(
        ask(),
        throwsAssistant(AssistantErrorCode.consentRequired),
      );
      await assistant.giveConsent(home.user.session);
      await ask();

      expect(ai.calls, 1);
    });

    test(
      'when the consent is version 3 then getConsentStatus returns false',
      () async {
        final home = await member();
        final row = (await consentRows()).single;
        await AiConsent.db.updateRow(
          sessionBuilder.build(),
          row.copyWith(version: 3),
        );

        expect(
          (await assistant.getConsentStatus(home.user.session)).granted,
          isFalse,
        );
        await expectLater(
          assistant.ask(
            home.user.session,
            home.familyId,
            null,
            'hỏi',
          ),
          throwsAssistant(AssistantErrorCode.consentRequired),
        );
      },
    );

    group('consent by recipient', () {
      final openAi = AiRecipient(id: 'openai', kind: AiRecipientKind.openai);

      test(
        'getConsentStatus reports the configured recipient (AC-1)',
        () async {
          final home = await member(consent: false);
          assistant.recipient = openAi;

          final view = await assistant.getConsentStatus(home.user.session);

          expect(view.granted, isFalse);
          expect(view.recipient.id, 'openai');
          expect(view.recipient.kind, AiRecipientKind.openai);
        },
      );

      test(
        'when the recipient changes then ask needs consent again, the AI is '
        'not called and the history stays (AC-2)',
        () async {
          final home = await member();
          await assistant.ask(home.user.session, home.familyId, null, 'một');
          final callsBefore = ai.calls;

          assistant.recipient = openAi;
          await expectLater(
            assistant.ask(home.user.session, home.familyId, null, 'hai'),
            throwsAssistant(AssistantErrorCode.consentRequired),
          );
          expect(ai.calls, callsBefore);
          expect(
            await AssistantConversation.db.count(sessionBuilder.build()),
            1,
          );

          await assistant.giveConsent(home.user.session);
          await assistant.ask(home.user.session, home.familyId, null, 'ba');
          expect(ai.calls, callsBefore + 1);
        },
      );

      test(
        'when consent was given to a new recipient and the server goes back '
        'then consent is required again (AC-2)',
        () async {
          final home = await member();
          assistant.recipient = openAi;
          await assistant.giveConsent(home.user.session);
          assistant.recipient = AiRecipient(
            id: 'gemini',
            kind: AiRecipientKind.gemini,
          );

          expect(
            (await assistant.getConsentStatus(home.user.session)).granted,
            isFalse,
          );
        },
      );

      test(
        'when the recipient changed but the new one was never agreed to and '
        'the server goes back then the old consent still works (AC-2)',
        () async {
          final home = await member();
          assistant.recipient = openAi;
          assistant.recipient = AiRecipient(
            id: 'gemini',
            kind: AiRecipientKind.gemini,
          );

          expect(
            (await assistant.getConsentStatus(home.user.session)).granted,
            isTrue,
          );
        },
      );

      test(
        'when giving consent for a stale recipient then nothing is written '
        'and recipientChanged is thrown (AC-3)',
        () async {
          final home = await member(consent: false);
          assistant.recipient = openAi;

          await expectLater(
            assistant.giveConsent(home.user.session, recipientId: 'gemini'),
            throwsAssistant(AssistantErrorCode.recipientChanged),
          );
          expect(await consentRows(), isEmpty);
        },
      );

      test('a consent row from before the migration counts for Gemini '
          '(AC-4)', () async {
        final home = await member();
        final row = (await consentRows()).single;

        expect(row.recipientId, 'gemini');
        expect(
          (await assistant.getConsentStatus(home.user.session)).granted,
          isTrue,
        );
      });
    });

    test(
      'getSettings defaults to false and updateSettings persists across '
      'revokeConsent and giveConsent',
      () async {
        final home = await member();
        final other = await member();

        final initial = await assistant.getSettings(
          home.user.session,
        );
        expect(initial.allowUnsavedMealPlan, isFalse);

        final updated = await assistant.updateSettings(
          home.user.session,
          true,
        );
        expect(updated.allowUnsavedMealPlan, isTrue);
        expect(
          (await assistant.getSettings(
            home.user.session,
          )).allowUnsavedMealPlan,
          isTrue,
        );

        await assistant.revokeConsent(home.user.session);
        await assistant.giveConsent(home.user.session);
        expect(
          (await assistant.getSettings(
            home.user.session,
          )).allowUnsavedMealPlan,
          isTrue,
        );

        // Cài đặt theo từng tài khoản, không ảnh hưởng người khác.
        expect(
          (await assistant.getSettings(
            other.user.session,
          )).allowUnsavedMealPlan,
          isFalse,
        );
      },
    );

    test('when the date rolls over in Vietnam then days follow UTC+7', () {
      final prompt = const AssistantPromptBuilder().build(
        [
          FridgeItem(
            familyId: const Uuid().v4obj(),
            foodItemId: const Uuid().v4obj(),
            foodItem: FoodItem(name: 'Cà rốt'),
            measuringUnitId: const Uuid().v4obj(),
            quantity: null,
            // Nửa đêm 06/12 giờ Việt Nam.
            expiry: DateTime.utc(2026, 12, 5, 17),
          ),
        ],
        // 00:30 ngày 05/12 giờ Việt Nam.
        DateTime.utc(2026, 12, 4, 17, 30),
      );

      expect(prompt, contains('(ngày 05/12/2026)'));
      expect(prompt, contains('F1. Cà rốt, hạn 06/12/2026 (còn 1 ngày)'));
    });

    // Khóa phần lời nhắc. Thiếu luật này thì mô hình thật lúc điền lúc bỏ
    // trống hạn khi người dùng nói "thứ sáu", "tuần sau".
    test('when building the prompt then relative expiry has a date rule', () {
      final prompt = const AssistantPromptBuilder().build(
        [],
        DateTime.utc(2026, 12, 7),
      );

      expect(prompt, contains('cũng là đã nói hạn'));
      expect(prompt, contains('tuần sau, tuần tới là hôm nay cộng 7 ngày'));
      expect(prompt, contains('tháng sau, tháng tới là hôm nay cộng 1 tháng'));
    });

    test(
      'when asking then extended family context is loaded privately and '
      'fetchContext loads extra meal plans, tasks, and monthly stats',
      () async {
        final home = await member();
        final me = await appUserIdOf(home.user);
        final other = await member();
        final them = await appUserIdOf(other.user);
        final session = sessionBuilder.build();
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(familyGroupId: home.familyId, appUserId: them),
        );
        await UserProfile.db.insertRow(
          session,
          UserProfile(
            authUserId: other.user.authUserId,
            email: 'secret@example.com',
            userName: 'nguoibimat',
            fullName: 'Nguyễn Văn Bí Mật',
          ),
        );
        await assistant.updateSettings(home.user.session, true);
        final now = DateTime.now().toUtc();
        final unit = await seedUnit('kg');
        final pork = await food('Thịt heo');
        await FridgeTransaction.db.insertRow(
          session,
          FridgeTransaction(
            familyId: home.familyId,
            foodItemId: pork.id!,
            measuringUnitId: unit.id!,
            quantityChange: 2,
            createdAt: now,
          ),
        );

        await MealPlanEntry.db.insert(session, [
          MealPlanEntry(
            familyGroupId: home.familyId,
            description: 'dinner',
            scheduledAt: now.add(const Duration(days: 1)),
            meals: [
              MealRecipe(
                name: 'Thịt kho',
                isPublic: false,
                ingredients: [],
                step: [],
              ),
            ],
          ),
          MealPlanEntry(
            familyGroupId: home.familyId,
            description: 'lunch',
            scheduledAt: now.add(const Duration(days: 20)),
            meals: [
              MealRecipe(
                name: 'Bún bò xa',
                isPublic: false,
                ingredients: [],
                step: [],
              ),
            ],
          ),
        ]);

        await FamilyTask.db.insert(session, [
          FamilyTask(
            name: 'Mua gia vị',
            description: '[PERSONAL] Mua nước mắm',
            items: [],
            familyGroupId: home.familyId,
            assignedToId: them,
            createById: me,
            dueDate: now.add(const Duration(days: 1)),
          ),
          FamilyTask(
            name: 'Việc riêng của người khác',
            description: '[PERSONAL] Bí mật',
            items: [],
            familyGroupId: home.familyId,
            assignedToId: them,
            createById: them,
          ),
          FamilyTask(
            name: 'Việc đã xong',
            description: '[DONE] Đã lau bếp',
            items: [],
            familyGroupId: home.familyId,
            assignedToId: me,
            createById: me,
          ),
        ]);

        final futureDate = now.add(const Duration(days: 20));
        final futureIso =
            '${futureDate.year.toString().padLeft(4, '0')}-'
            '${futureDate.month.toString().padLeft(2, '0')}-'
            '${futureDate.day.toString().padLeft(2, '0')}';

        ai.queuedResults = [
          completed(
            jsonEncode({
              'text': '',
              'allergyApplied': false,
              'suggestions': [],
              'fridgeChanges': [],
              'cookedRecipeRef': null,
              'actions': [],
              'fetchContext': [
                {
                  'kind': 'mealPlanRange',
                  'fromDate': futureIso,
                  'toDate': futureIso,
                },
                {'kind': 'allTasks', 'includeCompleted': true},
              ],
            }),
          ),
          completed(replyJson(text: 'Đã xem toàn bộ lịch ăn và công việc.')),
        ];

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Xem giúp lịch ăn 20 ngày nữa và việc đã xong.',
        );

        expect(reply.text, 'Đã xem toàn bộ lịch ăn và công việc.');
        expect(ai.calls, 2);
        expect(ai.responseSchemas, [
          responseSchema.withFetch,
          responseSchema.finalRound,
        ]);

        final round1Prompt = ai.systems[0];
        expect(round1Prompt, contains('M1.'));
        expect(round1Prompt, contains('Thịt kho'));
        expect(round1Prompt, isNot(contains('Bún bò xa')));
        expect(round1Prompt, contains('T1. [đang mở] Mua gia vị'));
        expect(round1Prompt, contains('Mua nước mắm'));
        expect(round1Prompt, isNot(contains('[PERSONAL]')));
        expect(round1Prompt, isNot(contains('Việc riêng của người khác')));
        expect(round1Prompt, isNot(contains('Việc đã xong')));
        expect(round1Prompt, contains('Thịt heo (kg)'));
        expect(round1Prompt, contains('allowUnsavedMealPlan: true'));
        expect(round1Prompt, isNot(contains('secret@example.com')));
        expect(round1Prompt, isNot(contains('Nguyễn Văn Bí Mật')));

        final round2Prompt = ai.systems[1];
        expect(round2Prompt, contains('Bún bò xa'));
        expect(round2Prompt, contains('[đã xong] Việc đã xong'));
        expect(round2Prompt, contains('Đã lau bếp'));
        expect(round2Prompt, isNot(contains('[DONE]')));
      },
    );
  });

  withServerpod('Given AssistantEndpoint quota', (sessionBuilder, endpoints) {
    late FakeAiChatClient ai;
    late AssistantHarness assistant;
    _useFakeAssistant(
      dailyLimit: 3,
      onSetup: (client, harness) {
        ai = client;
        assistant = harness;
      },
    );

    Future<({SignedInUser user, UuidValue familyId})> member({
      bool consent = true,
    }) => _createMember(sessionBuilder, endpoints, consent: consent);

    Future<AssistantReply> ask(
      ({SignedInUser user, UuidValue familyId}) m, [
      String question = 'Tủ còn gì?',
    ]) => assistant.ask(m.user.session, m.familyId, null, question);

    Future<List<int>> counts() async => [
      for (final row in await AssistantDailyUsage.db.find(
        sessionBuilder.build(),
      ))
        row.usedCount,
    ];

    test(
      'AC-2, AC-8 when the limit is used up then the next question is refused '
      'and the AI is not called',
      () async {
        final m = await member();

        for (final expected in [2, 1, 0]) {
          final reply = await ask(m);
          expect(reply.quota?.remaining, expected);
          expect(reply.quota?.dailyLimit, 3);
        }
        await expectLater(
          ask(m),
          throwsA(
            isA<AssistantException>()
                .having(
                  (e) => e.code,
                  'code',
                  AssistantErrorCode.quotaExceeded,
                )
                .having(
                  (e) => e.message,
                  'message',
                  'Bạn đã dùng hết 3 lượt hỏi hôm nay. '
                      'Lượt mới có từ 0 giờ.',
                ),
          ),
        );

        expect(ai.calls, 3);
        expect(await counts(), [3]);
      },
    );

    test(
      'AC-7 when nothing was asked then getQuota returns the full limit',
      () async {
        final m = await member(consent: false);

        final quota = await assistant.getQuota(m.user.session);

        expect((quota.dailyLimit, quota.remaining), (3, 3));
      },
    );

    test(
      'AC-7 when the limit drops below usage then remaining is zero',
      () async {
        final m = await member();
        await ask(m);
        await ask(m);
        assistant.dailyLimit = 1;

        final quota = await assistant.getQuota(m.user.session);

        expect((quota.dailyLimit, quota.remaining), (1, 0));
      },
    );

    test('AC-7 when signed out then getQuota is refused', () async {
      await expectLater(
        endpoints.assistant.getQuota(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'AC-3 when the answer is blocked for safety then it still counts',
      () async {
        final m = await member();
        ai.result = AiChatResult(text: '', stopReason: AiStopReason.blocked);

        final reply = await ask(m);

        expect(reply.quota?.remaining, 2);
        expect(await counts(), [1]);
      },
    );

    for (final (name, breakAi) in <(String, void Function())>[
      ('the AI is unavailable', () => ai.error = AiUnavailableError('503')),
      ('the AI client throws', () => ai.error = Exception('bất ngờ')),
      ('the AI returns broken JSON', () => ai.result = completed('{hỏng')),
      (
        'the API key is missing',
        () => assistant.client = null,
      ),
    ]) {
      test('AC-3 when $name then the reserved question is returned', () async {
        final m = await member();
        await ask(m);
        breakAi();

        await expectLater(
          ask(m),
          throwsAssistant(AssistantErrorCode.aiUnavailable),
        );

        expect(await counts(), [1]);
      });
    }

    test(
      'AC-3, AC-12 when the request is rejected early then nothing is counted',
      () async {
        final noConsent = await member(consent: false);
        final m = await member();
        final other = await member();

        await expectLater(
          ask(m, 'a' * 501),
          throwsAssistant(AssistantErrorCode.invalidInput),
        );
        await expectLater(
          ask(noConsent),
          throwsAssistant(AssistantErrorCode.consentRequired),
        );
        await expectLater(
          ask((user: m.user, familyId: other.familyId)),
          throwsAssistant(AssistantErrorCode.notMember),
        );

        expect(await counts(), isEmpty);
      },
    );

    test(
      'AC-1 when a user has two families then they share one limit',
      () async {
        final m = await member();
        final second = await endpoints.familyGroup.create(
          m.user.session,
          'Nhà B',
        );
        final inSecond = (user: m.user, familyId: second.id!);

        await ask(m);
        await ask(m);
        await ask(inSecond);

        await expectLater(
          ask(inSecond),
          throwsAssistant(AssistantErrorCode.quotaExceeded),
        );
        await expectLater(
          ask(m),
          throwsAssistant(AssistantErrorCode.quotaExceeded),
        );
      },
    );

    test('AC-6 when the limit is zero then the assistant is paused', () async {
      final m = await member();
      assistant.dailyLimit = 0;

      await expectLater(
        ask(m),
        throwsA(
          isA<AssistantException>().having(
            (e) => e.message,
            'message',
            AssistantQuotaService.pausedMessage,
          ),
        ),
      );
      final quota = await assistant.getQuota(m.user.session);

      expect((quota.dailyLimit, quota.remaining), (0, 0));
      expect(ai.calls, 0);
      expect(await counts(), isEmpty);
    });

    test(
      'when AI uses 2 rounds via fetchContext then quota decreases by only 1',
      () async {
        final m = await member();
        ai.queuedResults = [
          AiChatResult(
            text: jsonEncode({
              'text': '',
              'allergyApplied': false,
              'suggestions': [],
              'fridgeChanges': [],
              'cookedRecipeRef': null,
              'actions': [],
              'fetchContext': [
                {'kind': 'fullFridge'},
              ],
            }),
            stopReason: AiStopReason.completed,
            inputTokens: 100,
            outputTokens: 15,
          ),
          AiChatResult(
            text: replyJson(text: 'Đã kiểm tra toàn bộ tủ lạnh.'),
            stopReason: AiStopReason.completed,
            inputTokens: 200,
            outputTokens: 20,
          ),
        ];

        final reply = await ask(m, 'Kiểm tra hết tủ lạnh giúp mình.');

        expect(reply.text, 'Đã kiểm tra toàn bộ tủ lạnh.');
        expect(ai.calls, 2);
        expect(reply.quota?.dailyLimit, 3);
        expect(reply.quota?.remaining, 2);
        expect(await counts(), [1]);
      },
    );
  });

  withServerpod(
    'Given AssistantQuotaService with real transactions',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      final quotas = AssistantQuotaService();

      Future<(AuthUser, AppUser)> newUser() async {
        final session = sessionBuilder.build();
        final user = await signedInAs(sessionBuilder);
        addTearDown(
          () => AuthUser.db.deleteWhere(
            session,
            where: (t) => t.id.equals(user.authUserId),
          ),
        );
        await endpoints.assistant.getConsentStatus(user.session);
        final appUser = (await AppUser.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(user.authUserId),
        ))!;
        addTearDown(
          () => AppUser.db.deleteWhere(
            session,
            where: (t) => t.id.equals(appUser.id!),
          ),
        );
        final authUser = (await AuthUser.db.findById(
          session,
          user.authUserId,
        ))!;
        return (authUser, appUser);
      }

      Future<List<AssistantDailyUsage>> rows(int appUserId) =>
          AssistantDailyUsage.db.find(
            sessionBuilder.build(),
            where: (t) => t.appUserId.equals(appUserId),
            orderBy: (t) => t.usageDate,
          );

      test(
        'AC-4 when ten reservations race then only the limit succeeds',
        () async {
          final (_, appUser) = await newUser();

          final results = await Future.wait([
            for (var i = 0; i < 10; i++)
              quotas.reserve(sessionBuilder.build(), appUser.id!, limit: 3),
          ]);

          expect(results.nonNulls, hasLength(3));
          expect((await rows(appUser.id!)).single.usedCount, 3);
        },
      );

      test(
        'AC-1, AC-5 when the limit is above the 32 bit range then reservations '
        'still work',
        () async {
          final (_, appUser) = await newUser();
          final session = sessionBuilder.build();

          await quotas.reserve(session, appUser.id!, limit: 3000000000);
          // Lần hai đi qua nhánh ON CONFLICT, nơi giới hạn được so sánh.
          final second = await quotas.reserve(
            session,
            appUser.id!,
            limit: 3000000000,
          );

          expect(second?.remaining, 2999999998);
          expect((await rows(appUser.id!)).single.usedCount, 2);
        },
      );

      test(
        'AC-1, AC-3 when midnight passes in Vietnam then a new day starts and release '
        'uses the reserved day',
        () async {
          final (_, appUser) = await newUser();
          final session = sessionBuilder.build();

          final before = await quotas.reserve(
            session,
            appUser.id!,
            limit: 3,
            now: DateTime.utc(2026, 12, 5, 16, 59, 59),
          );
          await quotas.reserve(
            session,
            appUser.id!,
            limit: 3,
            now: DateTime.utc(2026, 12, 5, 17),
          );
          await quotas.release(session, before!);

          expect(
            [
              for (final r in await rows(appUser.id!))
                (r.usageDate, r.usedCount),
            ],
            [('2026-12-05', 0), ('2026-12-06', 1)],
          );
        },
      );

      test(
        'AC-14 when the account is deleted then its usage rows go too',
        () async {
          final (_, appUser) = await newUser();
          final session = sessionBuilder.build();
          await quotas.reserve(session, appUser.id!, limit: 3);

          await AppUser.db.deleteWhere(
            session,
            where: (t) => t.id.equals(appUser.id!),
          );

          expect(await rows(appUser.id!), isEmpty);
        },
      );
    },
  );

  withServerpod(
    'Given AssistantEndpoint with parallel calls',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('when consent is given twice at once then one row exists', () async {
        final user = await signedInAs(sessionBuilder);
        final session = sessionBuilder.build();
        addTearDown(
          () => AuthUser.db.deleteWhere(
            session,
            where: (t) => t.id.equals(user.authUserId),
          ),
        );
        await endpoints.assistant.getConsentStatus(user.session);
        final appUser = (await AppUser.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(user.authUserId),
        ))!;
        addTearDown(() => AppUser.db.deleteRow(session, appUser));

        await Future.wait([
          endpoints.assistant.giveConsent(user.session, 'gemini'),
          endpoints.assistant.giveConsent(user.session, 'gemini'),
        ]);

        final rows = await AiConsent.db.find(
          session,
          where: (t) => t.appUserId.equals(appUser.id!),
        );
        expect(rows, hasLength(1));
      });
    },
  );

  withServerpod('Given AssistantEndpoint conversations', (
    sessionBuilder,
    endpoints,
  ) {
    late FakeAiChatClient ai;
    late AssistantHarness assistant;
    _useFakeAssistant(
      dailyLimit: 10,
      onSetup: (client, harness) {
        ai = client;
        assistant = harness;
      },
    );

    Future<({SignedInUser user, UuidValue familyId})> member() =>
        _createMember(sessionBuilder, endpoints);

    test(
      'when asking without conversationId then a new conversation is created '
      'with title capped at 60 runes and reply returns its id',
      () async {
        final home = await member();
        final longQuestion =
            'Hôm nay nấu món gì ngon với đồ trong tủ lạnh của gia đình mình nhỉ?';
        ai.result = completed(replyJson(text: 'Bạn thử nấu canh chua cá nhé.'));

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          longQuestion,
        );

        expect(reply.conversationId, isNotNull);
        final view = await assistant.getConversation(
          home.user.session,
          reply.conversationId!,
        );
        expect(view.id, reply.conversationId);
        expect(view.title.runes.length, 60);
        expect(view.title, endsWith('…'));
        expect(view.messages, hasLength(2));
        expect(view.messages[0].role, AssistantRole.user);
        expect(view.messages[0].text, longQuestion);
        expect(view.messages[1].role, AssistantRole.assistant);
        expect(view.messages[1].text, 'Bạn thử nấu canh chua cá nhé.');
      },
    );

    test(
      'when continuing a conversation then earlier messages are sent to AI '
      'oldest first and capped at last 6 messages',
      () async {
        final home = await member();

        UuidValue? convId;
        for (var i = 1; i <= 4; i++) {
          ai.result = completed(replyJson(text: 'Đáp $i'));
          final reply = await assistant.ask(
            home.user.session,
            home.familyId,
            convId,
            'Hỏi $i',
          );
          convId ??= reply.conversationId;
          expect(reply.conversationId, convId);
        }

        // Lượt 4: 3 cặp trước đó (6 tin) + câu hỏi thứ 4.
        expect(ai.messages.map((m) => (m.role, m.text)).toList(), [
          (AssistantRole.user, 'Hỏi 1'),
          (AssistantRole.assistant, 'Đáp 1'),
          (AssistantRole.user, 'Hỏi 2'),
          (AssistantRole.assistant, 'Đáp 2'),
          (AssistantRole.user, 'Hỏi 3'),
          (AssistantRole.assistant, 'Đáp 3'),
          (AssistantRole.user, 'Hỏi 4'),
        ]);

        // Lượt 5: chỉ giữ 6 tin gần nhất (từ Hỏi 2..Đáp 4) + Hỏi 5.
        ai.result = completed(replyJson(text: 'Đáp 5'));
        await assistant.ask(
          home.user.session,
          home.familyId,
          convId,
          'Hỏi 5',
        );

        expect(ai.messages.map((m) => (m.role, m.text)).toList(), [
          (AssistantRole.user, 'Hỏi 2'),
          (AssistantRole.assistant, 'Đáp 2'),
          (AssistantRole.user, 'Hỏi 3'),
          (AssistantRole.assistant, 'Đáp 3'),
          (AssistantRole.user, 'Hỏi 4'),
          (AssistantRole.assistant, 'Đáp 4'),
          (AssistantRole.user, 'Hỏi 5'),
        ]);
      },
    );

    test(
      'when continuing another user or another family conversation then '
      'conversationNotFound is thrown and AI is not called',
      () async {
        final home = await member();
        final other = await member();
        final secondFamily = await endpoints.familyGroup.create(
          home.user.session,
          'Nhà B',
        );

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Hỏi trong nhà A',
        );
        final convId = reply.conversationId!;
        ai.calls = 0;

        // Người dùng khác dùng id này trong gia đình của họ.
        await expectLater(
          assistant.ask(
            other.user.session,
            other.familyId,
            convId,
            'Hỏi ké',
          ),
          throwsAssistant(AssistantErrorCode.conversationNotFound),
        );

        // Chính người dùng đó nhưng ở gia đình khác.
        await expectLater(
          assistant.ask(
            home.user.session,
            secondFamily.id!,
            convId,
            'Hỏi từ nhà B',
          ),
          throwsAssistant(AssistantErrorCode.conversationNotFound),
        );

        // Id không tồn tại.
        await expectLater(
          assistant.ask(
            home.user.session,
            home.familyId,
            const Uuid().v4obj(),
            'Hỏi id lạ',
          ),
          throwsAssistant(AssistantErrorCode.conversationNotFound),
        );

        expect(ai.calls, 0);
      },
    );

    test(
      'when AI fails then nothing is written to DB and quota is released',
      () async {
        final home = await member();
        ai.error = const AiUnavailableError('http', statusCode: 503);

        await expectLater(
          assistant.ask(
            home.user.session,
            home.familyId,
            null,
            'Tủ còn gì?',
          ),
          throwsAssistant(AssistantErrorCode.aiUnavailable),
        );

        final session = sessionBuilder.build();
        expect(await AssistantConversation.db.find(session), isEmpty);
        expect(await AssistantConversationMessage.db.find(session), isEmpty);
        final quota = await assistant.getQuota(home.user.session);
        expect(quota.remaining, 10);
      },
    );

    test(
      'when listing conversations then newest updated comes first and '
      'non-members are rejected',
      () async {
        final home = await member();
        final outsider = await member();

        final first = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Cuộc 1',
        );
        final second = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Cuộc 2',
        );

        // Cập nhật lại Cuộc 1 để nó mới hơn Cuộc 2.
        await assistant.ask(
          home.user.session,
          home.familyId,
          first.conversationId,
          'Hỏi thêm ở cuộc 1',
        );

        final list = await assistant.listConversations(
          home.user.session,
          home.familyId,
        );
        expect(list.map((c) => c.id), [
          first.conversationId,
          second.conversationId,
        ]);
        expect(list.first.title, 'Cuộc 1');

        final paged = await assistant.listConversations(
          home.user.session,
          home.familyId,
          limit: 1,
          offset: 1,
        );
        expect(paged.map((c) => c.id), [second.conversationId]);

        await expectLater(
          assistant.listConversations(
            outsider.user.session,
            home.familyId,
          ),
          throwsAssistant(AssistantErrorCode.notMember),
        );
      },
    );

    test(
      'when getting or deleting another user conversation then '
      'conversationNotFound is thrown and owner can delete',
      () async {
        final home = await member();
        final other = await member();
        final tomato = await FoodItem.db.insertRow(
          sessionBuilder.build(),
          FoodItem(name: 'Cà chua'),
        );
        ai.result = completed(
          replyJson(
            text: 'Gợi ý Trứng cà chua.',
            suggestions: [
              suggestion(
                ref: null,
                name: 'Trứng cà chua',
                have: const ['Trứng'],
                missing: const ['Cà chua'],
              ),
            ],
          ),
        );

        final reply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Nấu gì?',
        );
        final convId = reply.conversationId!;

        await expectLater(
          assistant.getConversation(other.user.session, convId),
          throwsAssistant(AssistantErrorCode.conversationNotFound),
        );
        await expectLater(
          assistant.deleteConversation(other.user.session, convId),
          throwsAssistant(AssistantErrorCode.conversationNotFound),
        );

        // Chủ cuộc mở lại thấy đủ thẻ món và missingItems.
        final reopened = await assistant.getConversation(
          home.user.session,
          convId,
        );
        final savedSuggestion = reopened.messages.last.suggestions.single;
        expect(savedSuggestion.name, 'Trứng cà chua');
        expect(savedSuggestion.missingItems.single.foodItem?.id, tomato.id);

        // Chủ cuộc xóa -> biến mất cùng tin nhắn.
        await assistant.deleteConversation(home.user.session, convId);
        await expectLater(
          assistant.getConversation(home.user.session, convId),
          throwsAssistant(AssistantErrorCode.conversationNotFound),
        );
        expect(
          await AssistantConversationMessage.db.find(
            sessionBuilder.build(),
            where: (t) => t.conversationId.equals(convId),
          ),
          isEmpty,
        );
      },
    );

    test(
      'when revoking consent then all of that user conversations are deleted '
      'while other users remain untouched',
      () async {
        final home = await member();
        final other = await member();

        await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Cuộc của tôi',
        );
        final otherReply = await assistant.ask(
          other.user.session,
          other.familyId,
          null,
          'Cuộc của người khác',
        );

        await assistant.revokeConsent(home.user.session);

        expect(
          (await assistant.getConsentStatus(home.user.session)).granted,
          isFalse,
        );
        expect(
          await assistant.listConversations(
            home.user.session,
            home.familyId,
          ),
          isEmpty,
        );
        final otherView = await assistant.getConversation(
          other.user.session,
          otherReply.conversationId!,
        );
        expect(otherView.title, 'Cuộc của người khác');
      },
    );

    test(
      'when deleteUnusedSince runs then only stale conversations are removed',
      () async {
        final home = await member();
        final staleReply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Cuộc cũ',
        );
        final freshReply = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Cuộc mới',
        );

        final session = sessionBuilder.build();
        final now = DateTime.now().toUtc();
        await AssistantConversation.db.updateWhere(
          session,
          columnValues: (t) => [
            t.updatedAt(now.subtract(const Duration(days: 31))),
          ],
          where: (t) => t.id.equals(staleReply.conversationId!),
        );

        await AssistantConversationCleanupFutureCall().cleanup(session);

        final remaining = await assistant.listConversations(
          home.user.session,
          home.familyId,
        );
        expect(remaining.map((c) => c.id), [freshReply.conversationId]);
      },
    );

    test(
      'when consent is revoked while ask is in flight then history is not saved '
      'and quota is still consumed',
      () async {
        final home = await member();
        ai
          ..entered = Completer<void>()
          ..release = Completer<void>();

        final pendingAsk = assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Tủ còn gì?',
        );
        await ai.entered!.future;
        await assistant.revokeConsent(home.user.session);
        ai.release!.complete();

        final reply = await pendingAsk;
        expect(reply.text, 'Bạn còn sữa tươi.');
        expect(reply.conversationId, isNull);
        expect(reply.quota?.remaining, 9);

        await assistant.giveConsent(home.user.session);
        final list = await assistant.listConversations(
          home.user.session,
          home.familyId,
        );
        expect(list, isEmpty);
      },
    );

    test(
      'when a second turn runs before previous updatedAt then message '
      'timestamps stay strictly increasing and do not interleave',
      () async {
        final home = await member();
        final first = await assistant.ask(
          home.user.session,
          home.familyId,
          null,
          'Lượt 1',
        );
        final convId = first.conversationId!;

        // Giả lập lượt trước vừa kết thúc ở mốc hơi vượt đồng hồ hiện tại
        // (tương đương hai lượt cách nhau dưới 1 ms hoặc lệch đồng hồ nhẹ).
        final session = sessionBuilder.build();
        final futureUserTime = DateTime.now().toUtc().add(
          const Duration(seconds: 5),
        );
        final futureReplyTime = futureUserTime.add(
          const Duration(milliseconds: 1),
        );
        final existingMessages = await AssistantConversationMessage.db.find(
          session,
          where: (t) => t.conversationId.equals(convId),
          orderByList: (t) => [t.createdAt.asc(), t.id.asc()],
        );
        await AssistantConversationMessage.db.updateRow(
          session,
          existingMessages[0].copyWith(createdAt: futureUserTime),
        );
        await AssistantConversationMessage.db.updateRow(
          session,
          existingMessages[1].copyWith(createdAt: futureReplyTime),
        );
        await AssistantConversation.db.updateWhere(
          session,
          columnValues: (t) => [t.updatedAt(futureReplyTime)],
          where: (t) => t.id.equals(convId),
        );

        ai.result = completed(replyJson(text: 'Trả lời lượt 2.'));
        await assistant.ask(
          home.user.session,
          home.familyId,
          convId,
          'Lượt 2',
        );

        final view = await assistant.getConversation(
          home.user.session,
          convId,
        );
        expect(view.messages.map((m) => m.text).toList(), [
          'Lượt 1',
          'Bạn còn sữa tươi.',
          'Lượt 2',
          'Trả lời lượt 2.',
        ]);
        for (var i = 1; i < view.messages.length; i++) {
          expect(
            view.messages[i].createdAt.isAfter(view.messages[i - 1].createdAt),
            isTrue,
          );
        }
      },
    );
  });

  withServerpod('Given AssistantAskService error mapping', (
    sessionBuilder,
    endpoints,
  ) {
    test(
      'AC-7 AC-9 unexpected error in identifyCaller maps to aiUnavailable and logs appUserId=null',
      () async {
        final session = sessionBuilder.build();
        final asks = AssistantAskService();
        final before = DateTime.now().toUtc().subtract(
          const Duration(seconds: 1),
        );

        await expectLater(
          asks.ask(
            session,
            identifyCaller: () async => throw StateError('db down'),
            authorize: (_) async {},
            familyGroupId: UuidValue.fromString(
              '018f0000-0000-7000-8000-000000000001',
            ),
            conversationId: null,
            question: 'Tủ còn gì?',
          ),
          throwsA(
            isA<AssistantException>().having(
              (e) => e.code,
              'code',
              AssistantErrorCode.aiUnavailable,
            ),
          ),
        );

        final logs = await LogEntry.db.find(
          session,
          where: (t) => t.time >= before,
          orderBy: (t) => t.id.desc(),
        );
        final line = logs
            .map((e) => e.message)
            .firstWhere((m) => m.startsWith('assistant.ask appUserId=null '));
        expect(line, contains('result=aiUnavailable'));
        expect(line, isNot(contains('Tủ còn gì?')));
      },
    );

    test(
      'AC-7 AC-9 unexpected error in authorize maps to aiUnavailable and logs appUserId',
      () async {
        final session = sessionBuilder.build();
        final asks = AssistantAskService();
        final before = DateTime.now().toUtc().subtract(
          const Duration(seconds: 1),
        );

        await expectLater(
          asks.ask(
            session,
            identifyCaller: () async => 987654,
            authorize: (_) async => throw StateError('unexpected auth failure'),
            familyGroupId: UuidValue.fromString(
              '018f0000-0000-7000-8000-000000000001',
            ),
            conversationId: null,
            question: 'Tối nay nấu gì?',
          ),
          throwsA(
            isA<AssistantException>().having(
              (e) => e.code,
              'code',
              AssistantErrorCode.aiUnavailable,
            ),
          ),
        );

        final logs = await LogEntry.db.find(
          session,
          where: (t) => t.time >= before,
          orderBy: (t) => t.id.desc(),
        );
        final line = logs
            .map((e) => e.message)
            .firstWhere((m) => m.startsWith('assistant.ask appUserId=987654 '));
        expect(line, contains('result=aiUnavailable'));
        expect(line, isNot(contains('Tối nay nấu gì?')));
      },
    );
  });
}
