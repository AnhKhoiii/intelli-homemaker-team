import 'dart:convert';

import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_instructions.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';
import 'support/assistant_parse.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_prompt_builder.dart';

final today = DateTime.utc(2026, 12, 5);

FoodItem food(String name) => FoodItem(id: const Uuid().v7obj(), name: name);

FridgeItem inFridge(FoodItem item, {int? days, double? quantity = 1}) =>
    FridgeItem(
      familyId: const Uuid().v7obj(),
      foodItemId: item.id!,
      foodItem: item,
      measuringUnitId: const Uuid().v7obj(),
      quantity: quantity,
      expiry: days == null ? null : today.add(Duration(days: days)),
    );

MealRecipe recipe(
  String name,
  List<FoodItem> ingredients, {
  String? id,
  int age = 0,
}) => MealRecipe(
  id: id == null ? const Uuid().v7obj() : UuidValue.fromString(id),
  name: name,
  isPublic: false,
  ingredients: [for (final f in ingredients) FoodItemInstance(foodItem: f)],
  step: [],
  createdAt: today.subtract(Duration(days: age)),
);

void main() {
  final service = MealSuggestionService();

  List<SuggestionCandidate> build(
    List<FridgeItem> fridge, {
    List<MealRecipe> home = const [],
    List<MealRecipe> public = const [],
  }) => service.buildCandidates(fridge, (home: home, public: public), today);

  List<String> names(List<SuggestionCandidate> candidates) => [
    for (final c in candidates) c.recipe.name,
  ];

  test('ranks by use soon, ratio, missing, home, newest', () {
    final soon = food('sắp hết');
    final later = food('còn lâu');
    final other = food('khác');
    final none = food('không có');
    final fridge = [
      inFridge(soon, days: 3),
      inFridge(later, days: 4),
      inFridge(other),
    ];

    final result = build(
      fridge,
      home: [
        recipe('đủ hết', [later, other]),
        recipe('dùng sớm', [soon, none]),
        recipe('một trên hai, cũ', [later, none], age: 5),
        recipe('một trên hai, mới', [later, none], age: 1),
        recipe('hai trên bốn', [later, other, none, food('x')]),
      ],
      public: [
        recipe('công khai', [later, none]),
      ],
    );

    expect(names(result), [
      'dùng sớm',
      'đủ hết',
      'một trên hai, mới',
      'một trên hai, cũ',
      'công khai',
      'hai trên bốn',
    ]);
    expect(result.map((c) => c.ref), ['R1', 'R2', 'R3', 'R4', 'R5', 'R6']);
    expect(result.first.useSoon, ['sắp hết']);
    expect(result[1].useSoon, isEmpty);
  });

  test('recent recipes keep their ref or continue the numbering', () {
    final egg = food('trứng');
    final fridge = [inFridge(egg)];
    final candidates = build(
      fridge,
      home: [
        recipe('một', [egg]),
        recipe('hai', [egg], age: 1),
        recipe('ba', [egg], age: 2),
      ],
    );
    final extra = recipe('mới', [egg]);

    final result = service.appendRecent(
      candidates,
      [candidates[1].recipe, recipe('rỗng', []), extra, extra],
      fridge,
      today,
    );

    expect(names(result), ['một', 'hai', 'ba', 'mới']);
    expect(result.map((c) => c.ref), ['R1', 'R2', 'R3', 'R4']);
  });

  test('expired or zero rows are not owned', () {
    final expired = food('quá hạn');
    final zero = food('hết');
    final unknown = food('không rõ số lượng');
    final twice = food('hai dòng');

    final card = build(
      [
        inFridge(expired, days: -1),
        inFridge(zero, quantity: 0, days: 1),
        inFridge(unknown, quantity: null),
        inFridge(twice, days: -2),
        inFridge(twice, days: 2),
        inFridge(twice, days: 30),
      ],
      home: [
        recipe('món', [expired, zero, unknown, twice]),
      ],
    ).single;

    expect(card.have, ['không rõ số lượng', 'hai dòng']);
    expect(card.useSoon, ['hai dòng']);
    expect(card.missing, ['quá hạn', 'hết']);
  });

  test('skips ingredients without an id and recipes left with none', () {
    final egg = food('trứng');
    final nameless = FoodItem(name: 'không id');

    final result = build(
      [inFridge(egg)],
      home: [
        recipe('chỉ không id', [nameless]),
        recipe('có trứng', [egg, nameless]),
      ],
    );

    expect(names(result), ['có trứng']);
    expect(result.single.missing, isEmpty);
  });

  test('AC-10 flattens names and caps them at 60 runes', () {
    expect(
      MealSuggestionService.flattenName('  Cà  •\n  chua  '),
      'Cà chua',
    );
    expect(
      MealSuggestionService.flattenName('ữ' * 61).runes.length,
      60,
    );
  });

  test('equal recipes keep a stable order by id', () {
    final egg = food('trứng');
    final a = recipe('a', [egg], id: '00000000-0000-7000-8000-000000000001');
    final b = recipe('b', [egg], id: '00000000-0000-7000-8000-000000000002');

    expect(names(build([inFridge(egg)], home: [b, a])), ['a', 'b']);
    expect(names(build([inFridge(egg)], home: [a, b])), ['a', 'b']);
  });

  test('caps at 15 and fills only with home recipes', () {
    final egg = food('trứng');
    final none = food('không có');
    final many = [
      for (var i = 0; i < 20; i++) recipe('khớp $i', [egg], age: i),
    ];
    expect(build([inFridge(egg)], home: many), hasLength(15));

    final result = build(
      [inFridge(egg)],
      home: [
        recipe('lấp cũ', [none], age: 9),
        recipe('lấp mới', [none], age: 1),
      ],
      public: [
        recipe('công khai khớp', [egg]),
        recipe('công khai không khớp', [none]),
      ],
    );

    expect(names(result), ['công khai khớp', 'lấp mới', 'lấp cũ']);
  });

  // Khóa phần lời nhắc. Việc mô hình có chọn thẻ hay không phải thử với AI thật.
  test('asks for cards only when nothing in the fridge is usable', () {
    final egg = food('trứng');
    bool hasRule(List<FridgeItem> fridge) => const AssistantPromptBuilder()
        .build(
          fridge,
          today,
        )
        .contains(AssistantInstructions.noUsableStock);

    expect(hasRule([]), isTrue);
    expect(hasRule([inFridge(egg, days: -1)]), isTrue);
    expect(hasRule([inFridge(egg, quantity: 0)]), isTrue);
    expect(hasRule([inFridge(egg, days: 0)]), isFalse);
    expect(hasRule([inFridge(egg, days: -1), inFridge(egg)]), isFalse);
  });

  test(
    'missingItems keeps food, quantity and unit in recipe order for missing only',
    () {
      final unitKgId = const Uuid().v7obj();
      final unitKg = MeasuringUnit(
        id: unitKgId,
        name: 'kg',
        baseUnitId: unitKgId,
        scaleFactor: 1,
      );
      final unitQuaId = const Uuid().v7obj();
      final unitQua = MeasuringUnit(
        id: unitQuaId,
        name: 'quả',
        baseUnitId: unitQuaId,
        scaleFactor: 1,
      );

      final fish = food('Cá basa');
      final tomato = food('Cà chua');
      final pineapple = food('Dứa');
      final okra = food('Đậu bắp');

      final soup = MealRecipe(
        id: const Uuid().v7obj(),
        name: 'Canh chua cá',
        isPublic: false,
        ingredients: [
          FoodItemInstance(
            foodItem: fish,
            quantity: 0.5,
            measuringUnit: unitKg,
          ),
          FoodItemInstance(
            foodItem: pineapple,
            quantity: 1,
            measuringUnit: unitQua,
          ),
          FoodItemInstance(
            foodItem: tomato,
            quantity: 2,
            measuringUnit: unitQua,
          ),
          FoodItemInstance(
            foodItem: okra,
            quantity: 0.2,
            measuringUnit: unitKg,
          ),
        ],
        step: [],
        createdAt: today,
      );

      final candidate = build(
        [inFridge(fish, days: 2), inFridge(tomato)],
        home: [soup],
      ).single;

      expect(candidate.missing, ['Dứa', 'Đậu bắp']);
      expect(candidate.missingItems, hasLength(2));
      expect(candidate.missingItems[0].foodItem?.id, pineapple.id);
      expect(candidate.missingItems[0].quantity, 1);
      expect(candidate.missingItems[0].measuringUnit?.id, unitQua.id);
      expect(candidate.missingItems[1].foodItem?.id, okra.id);
      expect(candidate.missingItems[1].quantity, 0.2);
      expect(candidate.missingItems[1].measuringUnit?.id, unitKg.id);

      final reply = parseReply(
        jsonEncode({
          'text': 'Gợi ý hai món.',
          'allergyApplied': false,
          'suggestions': [
            {
              'ref': 'R1',
              'name': 'Tên AI',
              'reason': 'Hợp.',
              'useSoon': <String>[],
              'have': <String>[],
              'missing': <String>[],
            },
            {
              'ref': null,
              'name': 'Món tự nghĩ',
              'reason': 'Nhanh.',
              'useSoon': <String>[],
              'have': <String>[],
              'missing': ['Dứa'],
            },
          ],
        }),
        candidates: [candidate],
        expiringSoon: const [],
      );

      expect(reply.suggestions[0].missingItems, hasLength(2));
      expect(reply.suggestions[0].missingItems[0].foodItem?.id, pineapple.id);
      expect(reply.suggestions[1].missingItems, isEmpty);
    },
  );
}
