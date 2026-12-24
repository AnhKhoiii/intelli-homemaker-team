import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_context_loader.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ask_deadline.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:serverpod/serverpod.dart' show Session, Uuid, UuidValue;
import 'package:test/test.dart';
import 'support/assistant_parse.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_prompt_builder.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/context_fetch_request.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';

class _FakeSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _QueuedAiClient implements AiChatClient {
  _QueuedAiClient(this.responses);

  final List<Duration> timeouts = [];

  /// Chạy khi một lượt gọi tới nơi, để test đẩy đồng hồ giả đi tiếp.
  void Function()? onCall;

  final List<AiChatResult> responses;
  final List<String> systems = [];
  final List<Map<String, Object?>?> schemas = [];
  int calls = 0;

  @override
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
    required Duration timeout,
    Map<String, Object?>? responseSchema,
  }) async {
    calls++;
    timeouts.add(timeout);
    onCall?.call();
    systems.add(system);
    schemas.add(responseSchema);
    return responses[calls - 1];
  }
}

class _StubContextLoader extends AssistantContextLoader {
  _StubContextLoader(this.initialBundle);

  final AssistantContextBundle initialBundle;
  List<ContextFetchRequest>? requestedWith;

  @override
  Future<AssistantContextBundle> loadDefault(
    Session session, {
    required int appUserId,
    required UuidValue familyGroupId,
    required DateTime now,
  }) async => initialBundle;

  @override
  Future<AssistantContextBundle> loadRequested(
    Session session, {
    required UuidValue familyGroupId,
    required AssistantContextBundle base,
    required List<ContextFetchRequest> requests,
    required DateTime now,
    int? appUserId,
  }) async {
    requestedWith = requests;
    var updated = base;
    for (final req in requests) {
      if (req.kind == ContextFetchKind.fullFridge) {
        updated = updated.copyWith(promptFridgeItems: updated.allFridgeItems);
      }
    }
    return updated;
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 5, 3);
  final familyId = const Uuid().v7obj();
  final unitId = const Uuid().v7obj();
  final unit = MeasuringUnit(
    id: unitId,
    name: 'cái',
    baseUnitId: unitId,
    scaleFactor: 1,
  );

  AiChatClient? aiClient;

  AssistantContextBundle makeLargeFridgeBundle(int count) {
    final all = [
      for (var i = 1; i <= count; i++)
        FridgeItem(
          familyId: familyId,
          foodItemId: const Uuid().v7obj(),
          foodItem: FoodItem(name: 'Món $i'),
          measuringUnitId: unitId,
          measuringUnit: unit,
          quantity: 1,
        ),
    ];
    return AssistantContextBundle(
      allFridgeItems: all,
      promptFridgeItems: all.take(200).toList(),
      mealPlans: const [],
      tasks: const [],
      monthlyStats: const [],
      statsYear: 2026,
      statsMonth: 12,
      allowUnsavedMealPlan: false,
    );
  }

  AssistantService buildService(
    AssistantContextBundle bundle,
    _StubContextLoader Function(AssistantContextBundle)? makeLoader,
  ) {
    final loader = makeLoader != null
        ? makeLoader(bundle)
        : _StubContextLoader(bundle);
    return AssistantService(
      contextLoader: loader,
      recipeLoader: (_, _, _) async => (
        home: const <MealRecipe>[],
        public: const <MealRecipe>[],
      ),
      unitLoader: (_) async => [unit],
      catalogLoader: (_) async => const [],
      clock: () => now,
      clients: (_) => aiClient,
    );
  }

  tearDown(() {
    aiClient = null;
  });

  AiChatResult fetchRound() => AiChatResult(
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
  );

  AiChatResult finalRound() => AiChatResult(
    text: jsonEncode({
      'text': 'Xong rồi nhé.',
      'allergyApplied': false,
      'suggestions': [],
      'fridgeChanges': [],
      'cookedRecipeRef': null,
      'actions': [],
    }),
    stopReason: AiStopReason.completed,
  );

  Future<AssistantReply> answerWith(
    _QueuedAiClient client,
    AskDeadline deadline,
  ) {
    aiClient = client;
    return buildService(makeLargeFridgeBundle(3), null).answer(
      _FakeSession(),
      appUserId: 1,
      familyGroupId: familyId,
      conversation: [
        AssistantChatMessage(role: AssistantRole.user, text: 'hỏi'),
      ],
      metrics: AssistantMetrics(),
      deadline: deadline,
    );
  }

  test('AC-5: round 1 uses 40 seconds then round 2 gets the last 10', () async {
    var clock = DateTime.utc(2026, 12, 16);
    final client = _QueuedAiClient([fetchRound(), finalRound()]);
    client.onCall = () {
      if (client.calls == 1) clock = clock.add(const Duration(seconds: 40));
    };

    await answerWith(client, AskDeadline(clock: () => clock));

    expect(client.timeouts, [
      AssistantLimits.askBudget,
      const Duration(seconds: 10),
    ]);
  });

  test(
    'AC-5: under 3 seconds left then round 2 is not sent and the ask fails',
    () async {
      var clock = DateTime.utc(2026, 12, 16);
      final client = _QueuedAiClient([fetchRound(), finalRound()]);
      client.onCall = () {
        if (client.calls == 1) clock = clock.add(const Duration(seconds: 48));
      };

      await expectLater(
        answerWith(client, AskDeadline(clock: () => clock)),
        throwsA(
          isA<AiUnavailableError>().having(
            (e) => e.reason,
            'reason',
            'timeout',
          ),
        ),
      );
      expect(client.calls, 1);
    },
  );

  AiChatResult replyWith(String text, List<Map<String, Object?>> actions) =>
      AiChatResult(
        text: jsonEncode({
          'text': text,
          'allergyApplied': false,
          'suggestions': [],
          'fridgeChanges': [],
          'cookedRecipeRef': null,
          'actions': actions,
          'fetchContext': <Object?>[],
        }),
        stopReason: AiStopReason.completed,
      );

  Map<String, Object?> badAction() => {
    'type': 'deleteTask',
    'ref': null,
    'targetRef': 'T99',
    'name': '',
    'title': null,
    'description': null,
    'missing': <String>[],
    'date': '',
    'mealType': '',
    'isCompleted': null,
  };

  group('AC-14: a swap in a meal with several dishes', () {
    // AI luôn điền `targetDish`, kể cả khi người dùng không nói món nào.
    Future<AssistantReply> swap(
      List<AssistantChatMessage> conversation, {
      String targetDish = 'Canh chua',
      String name = 'Phở bò',
      List<String> dishes = const ['Canh chua', 'Cá kho'],
    }) {
      aiClient = _QueuedAiClient([
        replyWith('Đã chuẩn bị đề xuất.', [
          {
            ...badAction(),
            'type': 'updateMealPlan',
            'targetRef': 'M1',
            'targetDish': targetDish,
            'name': name,
          },
        ]),
      ]);
      final bundle = makeLargeFridgeBundle(0).copyWith(
        allowUnsavedMealPlan: true,
        mealPlans: [
          IndexedMealPlan(
            ref: 'M1',
            entry: MealPlanEntry(
              id: const Uuid().v7obj(),
              familyGroupId: familyId,
              description: 'lunch',
              scheduledAt: DateTime.utc(2026, 12, 6, 5),
              meals: [
                for (final dish in dishes)
                  MealRecipe(name: dish, ingredients: [], step: []),
              ],
            ),
          ),
        ],
      );
      return buildService(bundle, null).answer(
        _FakeSession(),
        appUserId: 1,
        familyGroupId: familyId,
        conversation: conversation,
        metrics: AssistantMetrics(),
      );
    }

    AssistantChatMessage user(String text) =>
        AssistantChatMessage(role: AssistantRole.user, text: text);
    AssistantChatMessage assistant(String text) =>
        AssistantChatMessage(role: AssistantRole.assistant, text: text);

    // Ba câu đầu là câu thật đã làm Gemini tự chọn món.
    for (final (message, target, name) in [
      ('Đổi món ở bữa trưa ngày mai thành Phở bò', 'Canh chua', 'Phở bò'),
      ('Trưa mai thay bằng bún chả nhé', 'Canh chua', 'Bún chả'),
      ('Mình muốn đổi một món trưa mai sang gà kho', 'Cá kho', 'gà kho'),
      ('Bỏ cả món trưa mai, thay bằng phở', 'Cá kho', 'Phở'),
    ]) {
      test('"$message" names no dish so there is no card', () async {
        final reply = await swap(
          [user(message)],
          targetDish: target,
          name: name,
        );

        expect(reply.actions, isEmpty);
        expect(reply.text, endsWith(AssistantService.noProposalNote));
      });
    }

    for (final (message, target, name) in [
      ('Đổi canh chua trưa mai thành phở bò', 'Canh chua', 'Phở bò'),
      ('doi canh chua trua mai thanh pho bo', 'Canh chua', 'Phở bò'),
      ('Đổi món canh trưa mai sang phở bò', 'Canh chua', 'Phở bò'),
      ('Đổi cá kho trưa mai sang gà kho', 'Cá kho', 'Gà kho'),
      ('Đổi cá kho thành cá kho tộ', 'Cá kho', 'Cá kho tộ'),
    ]) {
      test('"$message" names the dish so the card stays', () async {
        final reply = await swap(
          [user(message)],
          targetDish: target,
          name: name,
        );

        expect(reply.actions.single.targetDish?.name, target);
      });
    }

    test('the dish may come from an earlier message of the user', () async {
      final reply = await swap([
        user('Đổi canh chua trưa mai'),
        assistant('Bạn muốn đổi sang món nào?'),
        user('Phở bò'),
      ]);

      expect(reply.actions, hasLength(1));
    });

    test('a dish only the assistant listed was not chosen', () async {
      final reply = await swap([
        user('Trưa mai ăn gì?'),
        assistant('Trưa mai có Canh chua và Cá kho.'),
        user('Đổi sang phở bò'),
      ]);

      expect(reply.actions, isEmpty);
    });

    test('a meal with one dish needs no name', () async {
      final reply = await swap(
        [user('Đổi món trưa mai thành Phở bò')],
        dishes: ['Canh chua'],
      );

      expect(reply.actions, hasLength(1));
    });
  });

  test('AC-9: every action dropped adds one line saying so', () async {
    final metrics = AssistantMetrics();
    aiClient = _QueuedAiClient([
      replyWith('Mình xóa việc đó nhé.', [badAction()]),
    ]);

    final reply = await buildService(makeLargeFridgeBundle(3), null).answer(
      _FakeSession(),
      appUserId: 1,
      familyGroupId: familyId,
      conversation: [AssistantChatMessage(role: AssistantRole.user, text: 'x')],
      metrics: metrics,
    );

    expect(reply.actions, isEmpty);
    expect(
      reply.text,
      'Mình xóa việc đó nhé.\n${AssistantService.noProposalNote}',
    );
    expect(metrics.actionsDropped, 1);
  });

  test('AC-9: nothing dropped means no extra line', () async {
    aiClient = _QueuedAiClient([replyWith('Chào bạn.', [])]);

    final reply = await buildService(makeLargeFridgeBundle(3), null).answer(
      _FakeSession(),
      appUserId: 1,
      familyGroupId: familyId,
      conversation: [AssistantChatMessage(role: AssistantRole.user, text: 'x')],
      metrics: AssistantMetrics(),
    );

    expect(reply.text, 'Chào bạn.');
  });

  test('AC-9: a long reply still ends within 2000 characters', () async {
    aiClient = _QueuedAiClient([
      replyWith('a' * 2000, [badAction()]),
    ]);

    final reply = await buildService(makeLargeFridgeBundle(3), null).answer(
      _FakeSession(),
      appUserId: 1,
      familyGroupId: familyId,
      conversation: [AssistantChatMessage(role: AssistantRole.user, text: 'x')],
      metrics: AssistantMetrics(),
    );

    expect(reply.text.runes.length, AssistantLimits.maxReplyLength);
    expect(reply.text, endsWith(AssistantService.noProposalNote));
  });

  test(
    'when round 1 asks for fullFridge then round 2 receives all items and '
    'responseSchemaFinal without fetchContext, and tokens are summed',
    () async {
      final client = _QueuedAiClient([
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
          inputTokens: 120,
          outputTokens: 15,
        ),
        AiChatResult(
          text: jsonEncode({
            'text': 'Tủ có đủ 205 món nhé.',
            'allergyApplied': false,
            'suggestions': [],
            'fridgeChanges': [],
            'cookedRecipeRef': null,
            'actions': [],
          }),
          stopReason: AiStopReason.completed,
          inputTokens: 300,
          outputTokens: 25,
        ),
      ]);
      aiClient = client;
      final bundle = makeLargeFridgeBundle(205);
      late _StubContextLoader loader;
      final service = buildService(
        bundle,
        (b) => loader = _StubContextLoader(b),
      );
      final metrics = AssistantMetrics();

      final reply = await service.answer(
        _FakeSession(),
        appUserId: 1,
        familyGroupId: familyId,
        conversation: [
          AssistantChatMessage(
            role: AssistantRole.user,
            text: 'Kiểm tra giúp mình món thứ 205.',
          ),
        ],
        metrics: metrics,
      );

      expect(client.calls, 2);
      expect(loader.requestedWith?.single.kind, ContextFetchKind.fullFridge);
      expect(client.schemas[0], responseSchema.withFetch);
      expect(client.schemas[1], responseSchema.finalRound);
      expect(
        (client.schemas[1]!['properties'] as Map).containsKey('fetchContext'),
        isFalse,
      );

      expect(
        RegExp(r'^F\d+\. ', multiLine: true).allMatches(client.systems[0]),
        hasLength(200),
      );
      expect(client.systems[0], contains('200/205'));
      expect(
        RegExp(r'^F\d+\. ', multiLine: true).allMatches(client.systems[1]),
        hasLength(205),
      );
      expect(client.systems[1], contains('F205. Món 205'));
      expect(client.systems[1], isNot(contains('200/205')));

      expect(metrics.fetchRound, isTrue);
      expect(metrics.itemCount, 205);
      expect(metrics.inputTokens, 420);
      expect(metrics.outputTokens, 40);
      expect(reply.text, 'Tủ có đủ 205 món nhé.');
    },
  );

  test(
    'when round 2 still returns fetchContext then server ignores it and '
    'never makes a 3rd call',
    () async {
      final client = _QueuedAiClient([
        AiChatResult(
          text: jsonEncode({
            'text': 'Đang lấy thêm.',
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
          inputTokens: 50,
          outputTokens: 10,
        ),
        AiChatResult(
          text: jsonEncode({
            'text': 'Xong rồi.',
            'allergyApplied': false,
            'suggestions': [],
            'fridgeChanges': [],
            'cookedRecipeRef': null,
            'actions': [],
            'fetchContext': [
              {'kind': 'allTasks', 'includeCompleted': true},
            ],
          }),
          stopReason: AiStopReason.completed,
          inputTokens: 80,
          outputTokens: 12,
        ),
        AiChatResult(
          text: jsonEncode({'text': 'Không được gọi'}),
          stopReason: AiStopReason.completed,
        ),
      ]);
      aiClient = client;
      final service = buildService(makeLargeFridgeBundle(205), null);
      final metrics = AssistantMetrics();

      final reply = await service.answer(
        _FakeSession(),
        appUserId: 1,
        familyGroupId: familyId,
        conversation: [
          AssistantChatMessage(role: AssistantRole.user, text: 'Tủ có gì?'),
        ],
        metrics: metrics,
      );

      expect(client.calls, 2);
      expect(metrics.fetchRound, isTrue);
      expect(metrics.inputTokens, 130);
      expect(metrics.outputTokens, 22);
      expect(reply.text, 'Xong rồi.');
    },
  );

  test(
    'when round 1 has empty or absent fetchContext then only 1 call is made',
    () async {
      for (final body in [
        {
          'text': 'Có 1 món.',
          'allergyApplied': false,
          'suggestions': [],
          'fridgeChanges': [],
          'cookedRecipeRef': null,
          'actions': [],
          'fetchContext': [],
        },
        {
          'text': 'Có 1 món.',
          'allergyApplied': false,
          'suggestions': [],
        },
      ]) {
        final client = _QueuedAiClient([
          AiChatResult(
            text: jsonEncode(body),
            stopReason: AiStopReason.completed,
            inputTokens: 40,
            outputTokens: 8,
          ),
        ]);
        aiClient = client;
        final service = buildService(makeLargeFridgeBundle(1), null);
        final metrics = AssistantMetrics();

        final reply = await service.answer(
          _FakeSession(),
          appUserId: 1,
          familyGroupId: familyId,
          conversation: [
            AssistantChatMessage(role: AssistantRole.user, text: 'Tủ có gì?'),
          ],
          metrics: metrics,
        );

        expect(client.calls, 1);
        expect(metrics.fetchRound, isFalse);
        expect(metrics.inputTokens, 40);
        expect(metrics.outputTokens, 8);
        expect(reply.text, 'Có 1 món.');
      }
    },
  );

  group('actions parsing (meal plans & family tasks)', () {
    final recipeId = const Uuid().v7obj();
    final fish = FoodItem(id: const Uuid().v7obj(), name: 'Cá');
    final tomato = FoodItem(id: const Uuid().v7obj(), name: 'Cà chua');
    final recipe = MealRecipe(
      id: recipeId,
      name: 'Canh cá',
      isPublic: false,
      ingredients: [FoodItemInstance(foodItem: fish)],
      step: [],
      createdAt: now,
    );
    final candidates = MealSuggestionService().buildCandidates(
      [
        FridgeItem(
          familyId: familyId,
          foodItemId: fish.id!,
          foodItem: fish,
          measuringUnitId: unitId,
          measuringUnit: unit,
          quantity: 1,
        ),
      ],
      (home: [recipe], public: const []),
      now,
    );

    final mealPlanId = const Uuid().v7obj();
    final mealPlans = [
      IndexedMealPlan(
        ref: 'M1',
        entry: MealPlanEntry(
          id: mealPlanId,
          familyGroupId: familyId,
          description: 'dinner',
          scheduledAt: DateTime.utc(2026, 12, 6, 5), // 2026-12-06 12:00 VN
          meals: [recipe],
        ),
      ),
    ];

    final taskId = const Uuid().v7obj();
    final tasks = [
      IndexedFamilyTask(
        ref: 'T1',
        task: FamilyTask(
          id: taskId,
          familyGroupId: familyId,
          assignedToId: 1,
          createById: 1,
          name: 'Lau bếp',
          description: 'Dọn dẹp sau bữa tối',
          items: const [],
        ),
        cleanDescription: 'Dọn dẹp sau bữa tối',
        isCompleted: false,
      ),
    ];

    List<AssistantAction> parseActions(
      List<Map<String, Object?>> actions, {
      bool allowUnsavedMealPlan = false,
    }) => parseReply(
      jsonEncode({
        'text': 'Mình đã chuẩn bị đề xuất.',
        'allergyApplied': false,
        'suggestions': [],
        'actions': actions,
      }),
      candidates: candidates,
      expiringSoon: const [],
      now: now,
      allowUnsavedMealPlan: allowUnsavedMealPlan,
      mealPlans: mealPlans,
      tasks: tasks,
    ).actions;

    test('addToMealPlan with ref: null is dropped when allowUnsavedMealPlan '
        'is false and kept when true', () {
      final raw = [
        {
          'type': 'addToMealPlan',
          'ref': null,
          'targetRef': null,
          'name': 'Bún bò Huế',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '2026-12-06',
          'mealType': 'lunch',
          'isCompleted': null,
        },
      ];

      expect(parseActions(raw, allowUnsavedMealPlan: false), isEmpty);

      final allowed = parseActions(raw, allowUnsavedMealPlan: true);
      expect(allowed, hasLength(1));
      expect(allowed.single.type, AssistantActionType.addToMealPlan);
      expect(allowed.single.isUnsavedMeal, isTrue);
      expect(allowed.single.meal.recipeId, isNull);
      expect(allowed.single.meal.name, 'Bún bò Huế');
      expect(allowed.single.mealType, 'lunch');
      expect(allowed.single.date, '2026-12-06');
    });

    test('addToMealPlan accepts snack mealType and marks saved recipe '
        'isUnsavedMeal: false', () {
      final actions = parseActions([
        {
          'type': 'addToMealPlan',
          'ref': 'R1',
          'targetRef': null,
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '2026-12-05',
          'mealType': 'snack',
          'isCompleted': null,
        },
      ]);

      expect(actions, hasLength(1));
      expect(actions.single.mealType, 'snack');
      expect(actions.single.meal.recipeId, recipeId);
      expect(actions.single.isUnsavedMeal, isFalse);
    });

    test('updateMealPlan and deleteMealPlan match M1 and drop M99', () {
      final updated = parseActions([
        {
          'type': 'updateMealPlan',
          'ref': null,
          'targetRef': 'M1',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': 'snack',
          'isCompleted': null,
        },
        {
          'type': 'updateMealPlan',
          'ref': null,
          'targetRef': 'M99',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '2026-12-07',
          'mealType': 'lunch',
          'isCompleted': null,
        },
      ]);

      expect(updated, hasLength(1));
      expect(updated.single.type, AssistantActionType.updateMealPlan);
      expect(updated.single.targetId, mealPlanId);
      expect(updated.single.targetLabel, contains('Canh cá'));
      // Không đổi ngày thì `date` rỗng, không chép lại ngày cũ.
      expect(updated.single.date, '');
      expect(updated.single.mealType, 'snack');
      expect(updated.single.targetDish, isNull);

      final deleted = parseActions([
        {
          'type': 'deleteMealPlan',
          'ref': null,
          'targetRef': 'M1',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
        {
          'type': 'deleteMealPlan',
          'ref': null,
          'targetRef': 'M99',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
      ]);

      expect(deleted, hasLength(1));
      expect(deleted.single.type, AssistantActionType.deleteMealPlan);
      expect(deleted.single.targetId, mealPlanId);
      expect(deleted.single.targetLabel, contains('06/12/2026'));
      expect(deleted.single.targetLabel, contains('bữa tối'));
      expect(deleted.single.targetLabel, contains('Canh cá'));
    });

    test('updateMealPlan enforces allowUnsavedMealPlan when changing to '
        'unsaved dish', () {
      final raw = [
        {
          'type': 'updateMealPlan',
          'ref': null,
          'targetRef': 'M1',
          'name': 'Phở gà',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
      ];

      expect(parseActions(raw, allowUnsavedMealPlan: false), isEmpty);

      final allowed = parseActions(raw, allowUnsavedMealPlan: true);
      expect(allowed, hasLength(1));
      expect(allowed.single.isUnsavedMeal, isTrue);
      expect(allowed.single.meal.name, 'Phở gà');
      expect(allowed.single.meal.recipeId, isNull);
    });

    test('createFamilyTask parses title, description, optional date, '
        'and strips control tags', () {
      final longTitle = 'A' * 160;
      final longDesc = 'B' * 1050;
      final actions = parseActions([
        {
          'type': 'createFamilyTask',
          'ref': null,
          'targetRef': null,
          'name': '',
          'title': '[PERSONAL] Dọn tủ lạnh [DONE]',
          'description': 'Lau sạch ngăn mát [DONE]',
          'missing': <String>[],
          'date': '2026-12-08',
          'mealType': '',
          'isCompleted': null,
        },
        {
          'type': 'createFamilyTask',
          'ref': null,
          'targetRef': null,
          'name': longTitle,
          'title': null,
          'description': longDesc,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
        {
          'type': 'createFamilyTask',
          'ref': null,
          'targetRef': null,
          'name': '',
          'title': 'Việc ngày sai',
          'description': null,
          'missing': <String>[],
          'date': '2026-02-30',
          'mealType': '',
          'isCompleted': null,
        },
      ]);

      expect(actions, hasLength(2));
      expect(actions[0].type, AssistantActionType.createFamilyTask);
      expect(actions[0].title, 'Dọn tủ lạnh');
      expect(actions[0].description, 'Lau sạch ngăn mát');
      expect(actions[0].date, '2026-12-08');
      expect(actions[0].meal.name, 'Dọn tủ lạnh');

      expect(actions[1].title!.runes.length, lessThanOrEqualTo(150));
      expect(actions[1].description!.runes.length, lessThanOrEqualTo(1000));
      expect(actions[1].date, '');
    });

    test('updateTask and deleteTask match T1, support isCompleted, '
        'and drop T99', () {
      final actions = parseActions([
        {
          'type': 'updateTask',
          'ref': null,
          'targetRef': 'T1',
          'name': '',
          'title': 'Lau bếp sạch [DONE]',
          'description': 'Nhớ lau cả bếp từ',
          'missing': ['Nước rửa chén'],
          'date': '2026-12-09',
          'mealType': '',
          'isCompleted': true,
        },
        {
          'type': 'updateTask',
          'ref': null,
          'targetRef': 'T2',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': false,
        },
        {
          'type': 'updateTask',
          'ref': null,
          'targetRef': 'T99',
          'name': '',
          'title': 'Không tồn tại',
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
        {
          'type': 'deleteTask',
          'ref': null,
          'targetRef': 'T1',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
        {
          'type': 'deleteTask',
          'ref': null,
          'targetRef': 'T99',
          'name': '',
          'title': null,
          'description': null,
          'missing': <String>[],
          'date': '',
          'mealType': '',
          'isCompleted': null,
        },
      ]);

      expect(actions, hasLength(2));

      expect(actions[0].type, AssistantActionType.updateTask);
      expect(actions[0].targetId, taskId);
      expect(actions[0].targetLabel, 'Lau bếp');
      expect(actions[0].title, 'Lau bếp sạch');
      expect(actions[0].description, 'Nhớ lau cả bếp từ');
      expect(actions[0].date, '2026-12-09');
      expect(actions[0].isCompleted, isTrue);
      expect(actions[0].meal.missing, ['Nước rửa chén']);

      expect(actions[1].type, AssistantActionType.deleteTask);
      expect(actions[1].targetId, taskId);
      expect(actions[1].targetLabel, 'Lau bếp');
    });

    test('deleteMealPlan label uses "bữa ăn" for odd or empty meal slots', () {
      final oddPlans = [
        for (final (i, slot) in <String?>['brunch', null, '  '].indexed)
          IndexedMealPlan(
            ref: 'M${i + 1}',
            entry: MealPlanEntry(
              id: const Uuid().v7obj(),
              familyGroupId: familyId,
              description: slot,
              scheduledAt: DateTime.utc(2026, 12, 6, 5),
              meals: [recipe],
            ),
          ),
      ];
      final reply = parseReply(
        jsonEncode({
          'text': 'ok',
          'allergyApplied': false,
          'suggestions': [],
          'actions': [
            for (final ref in ['M1', 'M2', 'M3'])
              {
                'type': 'deleteMealPlan',
                'ref': null,
                'targetRef': ref,
                'name': '',
                'title': null,
                'description': null,
                'missing': <String>[],
                'date': '',
                'mealType': '',
                'isCompleted': null,
              },
          ],
        }),
        candidates: candidates,
        expiringSoon: const [],
        now: now,
        mealPlans: oddPlans,
      );

      expect(reply.actions.map((a) => a.targetLabel), [
        '06/12/2026 - bữa ăn: Canh cá',
        '06/12/2026 - bữa ăn: Canh cá',
        '06/12/2026 - bữa ăn: Canh cá',
      ]);
    });

    test('actions with the same key are deduplicated and capped at 3', () {
      Map<String, Object?> task(String ref) => {
        'type': 'deleteTask',
        'ref': null,
        'targetRef': ref,
        'name': '',
        'title': null,
        'description': null,
        'missing': <String>[],
        'date': '',
        'mealType': '',
        'isCompleted': null,
      };
      final reply = parseReply(
        jsonEncode({
          'text': 'ok',
          'allergyApplied': false,
          'suggestions': [],
          'actions': [
            task('T1'),
            task('T1'),
            {...task('M1'), 'type': 'deleteMealPlan'},
            {...task('M1'), 'type': 'deleteMealPlan'},
            {...task('T1'), 'type': 'updateTask', 'title': 'Mới'},
            {...task('T1'), 'type': 'updateTask', 'description': 'Khác'},
          ],
        }),
        candidates: candidates,
        expiringSoon: const [],
        now: now,
        mealPlans: mealPlans,
        tasks: tasks,
      );

      expect(reply.actions, hasLength(3));
      expect(reply.actions.map((a) => a.type), [
        AssistantActionType.deleteTask,
        AssistantActionType.deleteMealPlan,
        AssistantActionType.updateTask,
      ]);
    });

    test('answer passes allowUnsavedMealPlan, mealPlans, tasks and resolves '
        'missing items on updateTask', () async {
      final client = _QueuedAiClient([
        AiChatResult(
          text: jsonEncode({
            'text': 'Mình đã chuẩn bị đề xuất.',
            'allergyApplied': false,
            'suggestions': [],
            'fridgeChanges': [],
            'cookedRecipeRef': null,
            'actions': [
              {
                'type': 'addToMealPlan',
                'ref': null,
                'targetRef': null,
                'name': 'Cháo gà',
                'title': null,
                'description': null,
                'missing': <String>[],
                'date': '2026-12-06',
                'mealType': 'snack',
                'isCompleted': null,
              },
              {
                'type': 'updateTask',
                'ref': null,
                'targetRef': 'T1',
                'name': '',
                'title': null,
                'description': null,
                'missing': ['Cà chua'],
                'date': '',
                'mealType': '',
                'isCompleted': true,
              },
            ],
            'fetchContext': <Object?>[],
          }),
          stopReason: AiStopReason.completed,
        ),
      ]);
      aiClient = client;
      final bundle = AssistantContextBundle(
        allFridgeItems: const [],
        promptFridgeItems: const [],
        mealPlans: mealPlans,
        tasks: tasks,
        monthlyStats: const [],
        statsYear: 2026,
        statsMonth: 12,
        allowUnsavedMealPlan: true,
      );
      final service = AssistantService(
        contextLoader: _StubContextLoader(bundle),
        recipeLoader: (_, _, _) async => (
          home: const <MealRecipe>[],
          public: const <MealRecipe>[],
        ),
        unitLoader: (_) async => [unit],
        catalogLoader: (_) async => [tomato],
        clock: () => now,
        clients: (_) => aiClient,
      );

      final reply = await service.answer(
        _FakeSession(),
        appUserId: 1,
        familyGroupId: familyId,
        conversation: [
          AssistantChatMessage(
            role: AssistantRole.user,
            text: 'Thêm cháo gà bữa phụ và thêm cà chua vào việc Lau bếp.',
          ),
        ],
        metrics: AssistantMetrics(),
      );

      expect(reply.actions, hasLength(2));
      expect(reply.actions[0].isUnsavedMeal, isTrue);
      expect(reply.actions[0].mealType, 'snack');
      expect(reply.actions[1].isCompleted, isTrue);
      expect(reply.actions[1].meal.missingItems.single.foodItem?.id, tomato.id);
    });
  });

  group('recipe CRUD actions & creator permissions', () {
    const ownerUserId = 1;
    const otherUserId = 2;
    final unitGId = const Uuid().v7obj();
    final unitG = MeasuringUnit(
      id: unitGId,
      name: 'g',
      baseUnitId: unitGId,
      scaleFactor: 1,
    );
    final unitQuaId = const Uuid().v7obj();
    final unitQua = MeasuringUnit(
      id: unitQuaId,
      name: 'quả',
      baseUnitId: unitQuaId,
      scaleFactor: 1,
    );

    final chicken = FoodItem(id: const Uuid().v7obj(), name: 'Thịt gà');
    final tomato = FoodItem(id: const Uuid().v7obj(), name: 'Cà chua');
    final garlic = FoodItem(id: const Uuid().v7obj(), name: 'Tỏi');

    final otherRecipe = MealRecipe(
      id: const Uuid().v7obj(),
      name: 'Gà kho sả',
      description: 'Món của người khác',
      mealType: 'dinner',
      prepTimeMinutes: 35,
      servings: 3,
      creatorId: otherUserId,
      isPublic: true,
      ingredients: [
        FoodItemInstance(
          foodItem: chicken,
          quantity: 500,
          measuringUnit: unitG,
        ),
      ],
      step: [MealRecipeStep(description: 'Kho gà với sả')],
      createdAt: now,
    );
    final ownRecipe = MealRecipe(
      id: const Uuid().v7obj(),
      name: 'Trứng chiên cà chua',
      description: 'Món tự tạo',
      mealType: 'lunch',
      prepTimeMinutes: 15,
      servings: 2,
      creatorId: ownerUserId,
      isPublic: false,
      ingredients: [
        FoodItemInstance(foodItem: tomato, quantity: 2, measuringUnit: unitQua),
      ],
      step: [MealRecipeStep(description: 'Chiên trứng cùng cà chua')],
      createdAt: now.subtract(const Duration(days: 1)),
    );

    final candidates = MealSuggestionService().buildCandidates(
      [
        FridgeItem(
          familyId: familyId,
          foodItemId: chicken.id!,
          foodItem: chicken,
          measuringUnitId: unitGId,
          measuringUnit: unitG,
          quantity: 500,
        ),
        FridgeItem(
          familyId: familyId,
          foodItemId: tomato.id!,
          foodItem: tomato,
          measuringUnitId: unitQuaId,
          measuringUnit: unitQua,
          quantity: 4,
        ),
      ],
      (home: [ownRecipe], public: [otherRecipe]),
      now,
      currentAppUserId: ownerUserId,
    );

    test('prompt marks [có quyền sửa/xóa] only for recipes owned by '
        'currentAppUserId', () {
      final prompt = const AssistantPromptBuilder().build(
        const [],
        now,
        candidates: candidates,
        units: [unitG, unitQua],
      );

      final r1 = candidates.firstWhere((c) => c.recipe.id == ownRecipe.id);
      final r2 = candidates.firstWhere((c) => c.recipe.id == otherRecipe.id);

      final ownerLine = prompt
          .split('\n')
          .firstWhere((line) => line.startsWith('${r1.ref}.'));
      final otherLine = prompt
          .split('\n')
          .firstWhere((line) => line.startsWith('${r2.ref}.'));

      expect(ownerLine, contains('Trứng chiên cà chua'));
      expect(ownerLine, contains('[có quyền sửa/xóa]'));
      expect(otherLine, contains('Gà kho sả'));
      expect(otherLine, isNot(contains('[có quyền sửa/xóa]')));
    });

    test('createRecipe resolves matched ingredients to FoodItemInstance and '
        'puts unknown items into unmatchedIngredients', () async {
      final client = _QueuedAiClient([
        AiChatResult(
          text: jsonEncode({
            'text': 'Mình đã chuẩn bị công thức Gà sốt cà chua để bạn lưu nhé.',
            'allergyApplied': false,
            'suggestions': [],
            'fridgeChanges': [],
            'cookedRecipeRef': null,
            'actions': [
              {
                'type': 'createRecipe',
                'ref': null,
                'targetRef': null,
                'name': 'Gà sốt cà chua',
                'title': null,
                'description': null,
                'missing': <String>[],
                'date': '',
                'mealType': '',
                'isCompleted': null,
                'recipeDraft': {
                  'name': '  Gà sốt cà chua  ',
                  'description': 'Món ngon đưa cơm',
                  'mealType': 'dinner',
                  'prepTimeMinutes': 25,
                  'servings': 3,
                  'ingredients': [
                    {'name': 'thit ga', 'quantity': 300, 'unit': 'G'},
                    {'name': 'Cà chua', 'quantity': null, 'unit': 'qua'},
                    {'name': 'Sốt bí truyền', 'quantity': 2, 'unit': 'thìa'},
                    {'name': 'Lá chanh', 'quantity': null, 'unit': null},
                  ],
                  'steps': ['  Ướp gà 10 phút  ', '', '  Sốt cùng cà chua  '],
                },
              },
            ],
            'fetchContext': <Object?>[],
          }),
          stopReason: AiStopReason.completed,
        ),
      ]);
      aiClient = client;
      final bundle = AssistantContextBundle(
        allFridgeItems: const [],
        promptFridgeItems: const [],
        mealPlans: const [],
        tasks: const [],
        monthlyStats: const [],
        statsYear: 2026,
        statsMonth: 12,
        allowUnsavedMealPlan: false,
      );
      final service = AssistantService(
        contextLoader: _StubContextLoader(bundle),
        recipeLoader: (_, _, _) async => (
          home: [ownRecipe],
          public: [otherRecipe],
        ),
        unitLoader: (_) async => [unitG, unitQua],
        catalogLoader: (_) async => [chicken, tomato, garlic],
        clock: () => now,
        clients: (_) => aiClient,
      );

      final reply = await service.answer(
        _FakeSession(),
        appUserId: ownerUserId,
        familyGroupId: familyId,
        conversation: [
          AssistantChatMessage(
            role: AssistantRole.user,
            text: 'Lưu công thức gà sốt cà chua giúp mình.',
          ),
        ],
        metrics: AssistantMetrics(),
      );

      expect(reply.actions, hasLength(1));
      final action = reply.actions.single;
      expect(action.type, AssistantActionType.createRecipe);
      expect(action.meal.name, 'Gà sốt cà chua');
      expect(action.date, '');

      final draft = action.recipeDraft;
      expect(draft, isNotNull);
      expect(draft!.name, 'Gà sốt cà chua');
      expect(draft.description, 'Món ngon đưa cơm');
      expect(draft.mealType, 'dinner');
      expect(draft.prepTimeMinutes, 25);
      expect(draft.servings, 3);
      expect(draft.steps, ['Ướp gà 10 phút', 'Sốt cùng cà chua']);

      expect(draft.ingredients, hasLength(2));
      expect(draft.ingredients[0].foodItem?.id, chicken.id);
      expect(draft.ingredients[0].quantity, 300);
      expect(draft.ingredients[0].measuringUnit?.id, unitG.id);
      expect(draft.ingredients[1].foodItem?.id, tomato.id);
      expect(draft.ingredients[1].quantity, 1);
      expect(draft.ingredients[1].measuringUnit?.id, unitQua.id);

      expect(draft.unmatchedIngredients, ['2 thìa Sốt bí truyền', 'Lá chanh']);
    });

    test('Review Focus #2: updateRecipe and deleteRecipe drop non-owner R1 '
        'and keep owner R2 with targetId and targetLabel', () {
      final r1 = candidates.firstWhere((c) => c.recipe.id == otherRecipe.id);
      final r2 = candidates.firstWhere((c) => c.recipe.id == ownRecipe.id);

      final reply = parseReply(
        jsonEncode({
          'text': 'Mình đã chuẩn bị đề xuất.',
          'allergyApplied': false,
          'suggestions': [],
          'actions': [
            {
              'type': 'updateRecipe',
              'ref': null,
              'targetRef': r1.ref,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': {
                'name': 'Gà kho sửa trộm',
                'description': null,
                'mealType': 'dinner',
                'prepTimeMinutes': 20,
                'servings': 2,
                'ingredients': [
                  {'name': 'Thịt gà', 'quantity': 200, 'unit': 'g'},
                ],
                'steps': ['Bước 1'],
              },
            },
            {
              'type': 'deleteRecipe',
              'ref': null,
              'targetRef': r1.ref,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': null,
            },
            {
              'type': 'updateRecipe',
              'ref': null,
              'targetRef': r2.ref,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': {
                'name': '',
                'description': 'Thêm tỏi cho thơm',
                'mealType': 'lunch',
                'prepTimeMinutes': 20,
                'servings': 4,
                'ingredients': [
                  {'name': 'Cà chua', 'quantity': 3, 'unit': 'quả'},
                  {'name': 'Tỏi', 'quantity': 2, 'unit': 'tép'},
                ],
                'steps': ['Phi tỏi', 'Chiên trứng cùng cà chua'],
              },
            },
            {
              'type': 'deleteRecipe',
              'ref': null,
              'targetRef': r2.ref,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': null,
            },
          ],
        }),
        candidates: candidates,
        expiringSoon: const [],
        now: now,
        catalog: [chicken, tomato, garlic],
        units: [unitG, unitQua],
      );

      expect(reply.actions, hasLength(2));

      final updated = reply.actions[0];
      expect(updated.type, AssistantActionType.updateRecipe);
      expect(updated.targetId, ownRecipe.id);
      expect(updated.targetLabel, ownRecipe.name);
      expect(updated.recipeDraft, isNotNull);
      expect(updated.recipeDraft!.name, ownRecipe.name);
      expect(updated.recipeDraft!.description, 'Thêm tỏi cho thơm');
      expect(updated.recipeDraft!.prepTimeMinutes, 20);
      expect(updated.recipeDraft!.servings, 4);
      expect(updated.recipeDraft!.ingredients, hasLength(2));
      expect(updated.recipeDraft!.ingredients[0].foodItem?.id, tomato.id);
      expect(updated.recipeDraft!.ingredients[0].quantity, 3);
      expect(updated.recipeDraft!.ingredients[0].measuringUnit?.id, unitQua.id);
      expect(updated.recipeDraft!.ingredients[1].foodItem?.id, garlic.id);
      expect(updated.recipeDraft!.ingredients[1].quantity, 2);
      expect(updated.recipeDraft!.ingredients[1].measuringUnit, isNull);
      expect(
        updated.recipeDraft!.steps,
        ['Phi tỏi', 'Chiên trứng cùng cà chua'],
      );

      final deleted = reply.actions[1];
      expect(deleted.type, AssistantActionType.deleteRecipe);
      expect(deleted.targetId, ownRecipe.id);
      expect(deleted.targetLabel, ownRecipe.name);
      expect(deleted.recipeDraft, isNull);
    });

    test('createRecipe sanitizes bounds and drops empty draft name', () {
      final reply = parseReply(
        jsonEncode({
          'text': 'Đã chuẩn bị.',
          'allergyApplied': false,
          'suggestions': [],
          'actions': [
            {
              'type': 'createRecipe',
              'ref': null,
              'targetRef': null,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': {
                'name': '   ',
                'description': null,
                'mealType': null,
                'prepTimeMinutes': null,
                'servings': null,
                'ingredients': <Object?>[],
                'steps': <String>[],
              },
            },
            {
              'type': 'createRecipe',
              'ref': null,
              'targetRef': null,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': {
                'name': 'M' * 160,
                'description': '   ',
                'mealType': 'brunch',
                'prepTimeMinutes': 2000,
                'servings': 0,
                'ingredients': <Object?>[],
                'steps': [
                  for (var i = 1; i <= 25; i++) 'Bước $i ${'x' * 510}',
                ],
              },
            },
          ],
        }),
        candidates: const [],
        expiringSoon: const [],
        now: now,
      );

      expect(reply.actions, hasLength(1));
      final draft = reply.actions.single.recipeDraft!;
      expect(draft.name.runes.length, lessThanOrEqualTo(150));
      expect(draft.description, isNull);
      expect(draft.mealType, isNull);
      expect(draft.prepTimeMinutes, isNull);
      expect(draft.servings, isNull);
      expect(draft.steps, hasLength(20));
      expect(draft.steps.first.runes.length, lessThanOrEqualTo(500));
    });

    test('updateRecipe falls back missing/empty draft fields to existing '
        'recipe and appendRecent preserves isEditable', () {
      final extraOwn = MealRecipe(
        id: const Uuid().v7obj(),
        name: 'Canh bí',
        description: 'Thanh mát',
        mealType: 'dinner',
        prepTimeMinutes: 20,
        servings: 2,
        creatorId: ownerUserId,
        isPublic: false,
        ingredients: [
          FoodItemInstance(foodItem: garlic, quantity: 1, measuringUnit: unitG),
        ],
        step: [MealRecipeStep(description: 'Nấu canh')],
        createdAt: now,
      );
      final extended = MealSuggestionService().appendRecent(
        candidates,
        [extraOwn],
        const [],
        now,
        currentAppUserId: ownerUserId,
      );
      final added = extended.firstWhere((c) => c.recipe.id == extraOwn.id);
      expect(added.isEditable, isTrue);

      final reply = parseReply(
        jsonEncode({
          'text': 'Đã chuẩn bị cập nhật.',
          'allergyApplied': false,
          'suggestions': [],
          'actions': [
            {
              'type': 'updateRecipe',
              'ref': null,
              'targetRef': added.ref,
              'name': '',
              'title': null,
              'description': null,
              'missing': <String>[],
              'date': '',
              'mealType': '',
              'isCompleted': null,
              'recipeDraft': {
                'name': '',
                'description': null,
                'mealType': null,
                'prepTimeMinutes': null,
                'servings': null,
                'ingredients': <Object?>[],
                'steps': <String>[],
              },
            },
          ],
        }),
        candidates: extended,
        expiringSoon: const [],
        now: now,
      );

      expect(reply.actions, hasLength(1));
      final draft = reply.actions.single.recipeDraft!;
      expect(draft.name, 'Canh bí');
      expect(draft.description, 'Thanh mát');
      expect(draft.mealType, 'dinner');
      expect(draft.prepTimeMinutes, 20);
      expect(draft.servings, 2);
      expect(draft.ingredients, hasLength(1));
      expect(draft.ingredients.single.foodItem?.id, garlic.id);
      expect(draft.steps, ['Nấu canh']);
    });

    test('responseSchema includes all 10 action types and recipeDraft', () {
      for (final schema in [
        responseSchema.finalRound,
        responseSchema.withFetch,
      ]) {
        final props = schema['properties'] as Map<String, Object?>;
        final actions = props['actions'] as Map<String, Object?>;
        final items = actions['items'] as Map<String, Object?>;
        final itemProps = items['properties'] as Map<String, Object?>;
        final typeEnum =
            (itemProps['type'] as Map<String, Object?>)['enum'] as List;
        final requiredFields = items['required'] as List;

        expect(
          typeEnum,
          containsAll([
            'createRecipe',
            'updateRecipe',
            'deleteRecipe',
            'addToMealPlan',
            'updateMealPlan',
            'deleteMealPlan',
            'createShoppingTask',
            'createFamilyTask',
            'updateTask',
            'deleteTask',
          ]),
        );
        expect(typeEnum, hasLength(AssistantActionType.values.length));
        expect(itemProps.containsKey('recipeDraft'), isTrue);
        expect(requiredFields, contains('recipeDraft'));
      }
    });
  });
}
