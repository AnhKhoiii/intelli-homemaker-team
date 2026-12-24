// File mẫu (golden) chụp từ code cũ của `AssistantService`. Chúng canh giữ
// AC-1 của spec 0007: nội dung gửi sang AI không đổi một ký tự.
// Chỉ chụp lại khi cố ý sửa lời nhắc: `UPDATE_GOLDENS=1 dart test <file>`.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/gemini_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/openai_chat_client.dart';
import 'package:serverpod/serverpod.dart' show Uuid;
import 'package:test/test.dart';

import 'support/golden.dart';
import 'support/assistant_parse.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_prompt_builder.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_instructions.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';

void main() {
  // 10:00 sáng thứ Bảy 2026-12-05 giờ Việt Nam.
  final now = DateTime.utc(2026, 12, 5, 3);
  final familyId = const Uuid().v7obj();
  final unitId = const Uuid().v7obj();
  final unit = MeasuringUnit(
    id: unitId,
    name: 'cái',
    baseUnitId: unitId,
    scaleFactor: 1,
  );
  final kg = MeasuringUnit(
    id: const Uuid().v7obj(),
    name: 'kg',
    baseUnitId: unitId,
    scaleFactor: 1,
  );

  /// Hạn là ngày lịch Việt Nam [day] của tháng 12/2026.
  DateTime expiryOn(int day) => DateTime.utc(2026, 12, day - 1, 17);

  FridgeItem item(
    String name, {
    double? quantity = 1,
    MeasuringUnit? measuringUnit,
    DateTime? expiry,
  }) => FridgeItem(
    familyId: familyId,
    foodItemId: const Uuid().v7obj(),
    foodItem: FoodItem(name: name),
    measuringUnitId: unitId,
    measuringUnit: measuringUnit ?? unit,
    quantity: quantity,
    expiry: expiry,
  );

  SuggestionCandidate candidate(
    String ref,
    String name, {
    String? mealType,
    int? minutes,
    bool editable = false,
  }) => SuggestionCandidate(
    ref: ref,
    recipe: MealRecipe(
      name: name,
      mealType: mealType,
      prepTimeMinutes: minutes,
      ingredients: const [],
      step: const [],
    ),
    isHome: true,
    isEditable: editable,
    useSoon: const [],
    have: const [],
    missing: const [],
    missingItems: const [],
    ingredientLabels: const [
      (name: 'Trứng', state: IngredientState.have),
      (name: 'Cà chua', state: IngredientState.useSoon),
      (name: 'Hành', state: IngredientState.missing),
    ],
  );

  MealPlanEntry plan(String? slot, DateTime? at, List<String> dishes) =>
      MealPlanEntry(
        familyGroupId: familyId,
        description: slot,
        scheduledAt: at,
        meals: [
          for (final d in dishes)
            MealRecipe(name: d, ingredients: const [], step: const []),
        ],
      );

  AssistantContextBundle bundle({
    List<FridgeItem> items = const [],
    int? total,
    List<IndexedMealPlan> mealPlans = const [],
    List<IndexedFamilyTask> tasks = const [],
    List<FridgeFoodMonthlyStat> stats = const [],
    bool allowUnsaved = false,
    List<ExtraContextSection> extra = const [],
  }) {
    final all = total == null
        ? items
        : [...items, for (var i = items.length; i < total; i++) item('Phụ $i')];
    return AssistantContextBundle(
      allFridgeItems: all,
      promptFridgeItems: items,
      mealPlans: mealPlans,
      tasks: tasks,
      monthlyStats: stats,
      statsYear: 2026,
      statsMonth: 12,
      allowUnsavedMealPlan: allowUnsaved,
      extraSections: extra,
    );
  }

  String prompt(
    List<FridgeItem> items, {
    List<SuggestionCandidate> candidates = const [],
    List<MeasuringUnit> units = const [],
    AssistantContextBundle? context,
  }) => const AssistantPromptBuilder().build(
    items,
    now,
    candidates: candidates,
    units: units,
    bundle: context,
  );

  IndexedFamilyTask task(
    String ref,
    String name,
    String? description, {
    bool done = false,
  }) => IndexedFamilyTask(
    ref: ref,
    task: FamilyTask(
      name: name,
      description: description,
      items: const [],
      familyGroupId: familyId,
      assignedToId: 1,
      createById: 1,
      dueDate: expiryOn(8),
    ),
    cleanDescription: description ?? '',
    isCompleted: done,
  );

  AssistantContextBundle fullBundle({required bool allowUnsaved}) => bundle(
    items: [item('Cà chua', expiry: expiryOn(6))],
    mealPlans: [
      IndexedMealPlan(
        ref: 'M1',
        entry: plan('lunch', expiryOn(6), ['Canh cà', 'Cơm']),
      ),
      IndexedMealPlan(ref: 'M2', entry: plan('snack', expiryOn(7), [])),
    ],
    tasks: [
      task('T1', 'Đi chợ', 'Mua rau'),
      task('T2', 'Rửa bát', null),
      task('T3', 'Lau nhà', 'đã xong', done: true),
    ],
    stats: [
      FridgeFoodMonthlyStat(
        foodItem: FoodItem(name: 'Trứng'),
        unitName: 'quả',
        openingQuantity: 2,
        totalAdded: 10,
        totalConsumed: 4.5,
        closingQuantity: 7.5,
        entries: const [],
      ),
    ],
    allowUnsaved: allowUnsaved,
  );

  group('lời nhắc', () {
    test('tủ trống, không có ngữ cảnh', () {
      expectGolden('assistant/prompt_empty_fridge.txt', prompt(const []));
    });

    test('tủ chỉ còn đồ quá hạn', () {
      expectGolden(
        'assistant/prompt_only_expired.txt',
        prompt(
          [
            item('Sữa', expiry: expiryOn(1)),
            item('Rau muống', expiry: expiryOn(4)),
          ],
          units: [unit],
        ),
      );
    });

    test('đồ không ghi hạn, hết hạn hôm nay và còn hạn', () {
      expectGolden(
        'assistant/prompt_mixed_expiry.txt',
        prompt(
          [
            item('Gạo', quantity: 5, measuringUnit: kg),
            item('Trứng', quantity: 0.5, expiry: expiryOn(5)),
            item('Thịt\nba   chỉ', quantity: 1.25, expiry: expiryOn(9)),
            item('Hành', quantity: null, expiry: expiryOn(6)),
          ],
          candidates: [candidate('R1', 'Trứng chiên', minutes: 10)],
          units: [unit, kg],
        ),
      );
    });

    test('hơn 200 món chỉ hiện 200', () {
      final items = [for (var i = 1; i <= 200; i++) item('Món $i')];
      expectGolden(
        'assistant/prompt_over_200_items.txt',
        prompt(items, context: bundle(items: items, total: 205)),
      );
    });

    test('đủ R, M, T, thống kê, đơn vị, cài đặt tắt', () {
      expectGolden(
        'assistant/prompt_full_context_unsaved_off.txt',
        prompt(
          [item('Cà chua', expiry: expiryOn(6))],
          candidates: [
            candidate('R1', 'Canh cà', mealType: 'dinner', minutes: 25),
            candidate('R2', 'Cháo', mealType: 'breakfast', editable: true),
          ],
          units: [unit, kg],
          context: fullBundle(allowUnsaved: false),
        ),
      );
    });

    test('đủ R, M, T, thống kê, đơn vị, cài đặt bật', () {
      expectGolden(
        'assistant/prompt_full_context_unsaved_on.txt',
        prompt(
          [item('Cà chua', expiry: expiryOn(6))],
          candidates: [candidate('R1', 'Canh cà', mealType: 'dinner')],
          units: [unit],
          context: fullBundle(allowUnsaved: true),
        ),
      );
    });

    test('tên bữa ăn lạ và trống ở lịch ăn và công thức', () {
      expectGolden(
        'assistant/prompt_odd_meal_slots.txt',
        prompt(
          [item('Cá', expiry: expiryOn(7))],
          candidates: [
            candidate('R1', 'Món A', mealType: 'brunch', minutes: 5),
            candidate('R2', 'Món B', mealType: '  LUNCH '),
            candidate('R3', 'Món C', mealType: null),
          ],
          context: bundle(
            items: [item('Cá', expiry: expiryOn(7))],
            mealPlans: [
              IndexedMealPlan(
                ref: 'M1',
                entry: plan('brunch', expiryOn(8), ['Món X']),
              ),
              IndexedMealPlan(ref: 'M2', entry: plan(null, null, [])),
              IndexedMealPlan(
                ref: 'M3',
                entry: plan(' Dinner ', expiryOn(9), ['A', 'B']),
              ),
            ],
          ),
        ),
      );
    });

    test('ba loại dữ liệu bổ sung, danh sách rỗng', () {
      expectGolden(
        'assistant/prompt_extra_sections_text.txt',
        prompt(
          const [],
          context: bundle(
            extra: const [
              MealPlanRangeSection(
                fromDate: '2026-12-05',
                toDate: '2026-12-10',
                plans: [],
              ),
              TaskListSection(includeCompleted: false, tasks: []),
              MonthlyStatsSection(year: 2026, month: 11, stats: []),
            ],
          ),
        ),
      );
    });
  });

  group('khuôn JSON', () {
    test('lượt 1 có fetchContext', () {
      expectGolden(
        'assistant/schema_with_fetch.json',
        prettyJson(responseSchema.withFetch),
      );
    });

    test('lượt cuối không có fetchContext', () {
      expectGolden(
        'assistant/schema_final.json',
        prettyJson(responseSchema.finalRound),
      );
    });
  });

  group('thân HTTP', () {
    final messages = [
      AssistantChatMessage(role: AssistantRole.user, text: 'Chào'),
      AssistantChatMessage(role: AssistantRole.assistant, text: 'Xin chào'),
      AssistantChatMessage(role: AssistantRole.user, text: 'Tủ có gì?'),
    ];

    Future<http.Request> capture(
      AiChatClient Function(http.Client) make, {
      required Object response,
      Map<String, Object?>? schema,
    }) async {
      late http.Request captured;
      final client = make(
        MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode(response),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await client.complete(
        system: AssistantInstructions.base,
        timeout: const Duration(seconds: 30),
        messages: messages,
        responseSchema: schema,
      );
      return captured;
    }

    final geminiAnswer = {
      'status': 'completed',
      'steps': [
        {
          'type': 'model_output',
          'content': [
            {'type': 'text', 'text': '{}'},
          ],
        },
      ],
      'usage': {'total_input_tokens': 1, 'total_output_tokens': 1},
    };
    final openAiAnswer = {
      'status': 'completed',
      'output': [
        {
          'type': 'message',
          'role': 'assistant',
          'content': [
            {'type': 'output_text', 'text': '{}'},
          ],
        },
      ],
      'usage': {'input_tokens': 1, 'output_tokens': 1},
    };

    String render(http.Request request) =>
        '${request.method} ${request.url}\n'
        '${prettyJson(Map.fromEntries(request.headers.entries.where((e) => e.key != 'content-length').map((e) => MapEntry(e.key, e.key == 'x-goog-api-key' || e.key == 'authorization' ? '<khóa>' : e.value))))}\n'
        '${prettyJson(jsonDecode(request.body))}\n';

    test('Gemini có khuôn JSON', () async {
      final request = await capture(
        (c) => GeminiChatClient(
          'khoa-bi-mat',
          model: 'gemini-3.5-flash-lite',
          httpClient: c,
        ),
        response: geminiAnswer,
        schema: responseSchema.withFetch,
      );
      expectGolden('assistant/gemini_body_with_schema.txt', render(request));
    });

    test('Gemini không có khuôn JSON', () async {
      final request = await capture(
        (c) => GeminiChatClient(
          'khoa-bi-mat',
          model: 'gemini-3.5-flash-lite',
          httpClient: c,
        ),
        response: geminiAnswer,
      );
      expectGolden('assistant/gemini_body_no_schema.txt', render(request));
    });

    test('OpenAI có khuôn JSON, đã bỏ maxItems', () async {
      final request = await capture(
        (c) => OpenAiChatClient(
          'sk-khoa-bi-mat',
          model: 'gpt-6-luna',
          httpClient: c,
        ),
        response: openAiAnswer,
        schema: responseSchema.withFetch,
      );
      expectGolden('assistant/openai_body_with_schema.txt', render(request));
    });

    test('OpenAI khuôn lượt cuối', () async {
      final request = await capture(
        (c) => OpenAiChatClient(
          'sk-khoa-bi-mat',
          model: 'gpt-6-luna',
          httpClient: c,
        ),
        response: openAiAnswer,
        schema: responseSchema.finalRound,
      );
      expectGolden('assistant/openai_body_final_schema.txt', render(request));
    });

    test('OpenAI không có khuôn JSON', () async {
      final request = await capture(
        (c) => OpenAiChatClient(
          'sk-khoa-bi-mat',
          model: 'gpt-6-luna',
          httpClient: c,
        ),
        response: openAiAnswer,
      );
      expectGolden('assistant/openai_body_no_schema.txt', render(request));
    });

    test('OpenAI mức suy luận trống', () async {
      final request = await capture(
        (c) => OpenAiChatClient(
          'sk-khoa-bi-mat',
          model: 'gpt-6-luna',
          reasoningEffort: '',
          httpClient: c,
        ),
        response: openAiAnswer,
        schema: responseSchema.finalRound,
      );
      expectGolden(
        'assistant/openai_body_empty_reasoning.txt',
        render(request),
      );
    });
  });
}
