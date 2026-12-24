import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

/// 10:00 ngày 05/12/2026 giờ Việt Nam.
final now = DateTime.utc(2026, 12, 5, 3);

FoodItem food(String name) => FoodItem(id: const Uuid().v7obj(), name: name);

void main() {
  final fish = food('Cá');
  final pineapple = food('Dứa');
  final canhChua = MealRecipe(
    id: const Uuid().v7obj(),
    name: 'Canh chua',
    isPublic: false,
    ingredients: [
      FoodItemInstance(foodItem: fish),
      FoodItemInstance(foodItem: pineapple),
    ],
    step: [],
    createdAt: now,
  );
  final fridge = [
    FridgeItem(
      familyId: const Uuid().v7obj(),
      foodItemId: fish.id!,
      foodItem: fish,
      measuringUnitId: const Uuid().v7obj(),
      quantity: 1,
    ),
  ];
  final candidates = MealSuggestionService().buildCandidates(fridge, (
    home: [canhChua],
    public: [],
  ), now);

  List<AssistantAction> parse(List<Map<String, Object?>> actions) =>
      AssistantService.parseReply(
        jsonEncode({
          'text': 'Mình đã chuẩn bị đề xuất.',
          'allergyApplied': false,
          'suggestions': [],
          'actions': actions,
        }),
        candidates: candidates,
        expiringSoon: const [],
        now: now,
      ).actions;

  Map<String, Object?> action({
    String type = 'addToMealPlan',
    String? ref = 'R1',
    String name = 'tên AI viết',
    List<String> missing = const ['đồ AI viết'],
    String date = '2026-12-06',
    String mealType = 'dinner',
  }) => {
    'type': type,
    'ref': ref,
    'name': name,
    'missing': missing,
    'date': date,
    'mealType': mealType,
  };

  test('a meal plan action uses the server recipe data', () {
    final actions = parse([action()]);

    expect(actions, hasLength(1));
    final added = actions.single;
    expect(added.type, AssistantActionType.addToMealPlan);
    expect(added.meal.recipeId, canhChua.id);
    expect(added.meal.name, 'Canh chua');
    expect(added.meal.missing, ['Dứa']);
    expect(added.date, '2026-12-06');
    expect(added.mealType, 'dinner');
  });

  test('a shopping action for a recipe lists the real missing food', () {
    final actions = parse([
      action(type: 'createShoppingTask', mealType: '', date: '2026-12-05'),
    ]);

    expect(actions.single.type, AssistantActionType.createShoppingTask);
    expect(actions.single.meal.missing, ['Dứa']);
    expect(actions.single.mealType, isNull);
  });

  test('a shopping action without recipe keeps the given names', () {
    final actions = parse([
      action(
        type: 'createShoppingTask',
        ref: null,
        name: ' Bún\nriêu ',
        missing: ['Cua đồng', ''],
        mealType: '',
      ),
    ]);

    expect(actions.single.meal.recipeId, isNull);
    expect(actions.single.meal.name, 'Bún riêu');
    expect(actions.single.meal.missing, ['Cua đồng']);
  });

  test('invalid actions are dropped instead of guessed', () {
    final actions = parse([
      action(type: 'deleteEverything'),
      action(ref: 'R99'),
      action(ref: null),
      action(mealType: 'supper'),
      action(date: '2026-12-04'),
      action(date: '2027-02-04'),
      action(date: '2026-02-30'),
      action(date: 'mai'),
      action(type: 'createShoppingTask', ref: null, missing: [], mealType: ''),
    ]);

    expect(actions, isEmpty);
  });

  test('keeps at most three unique actions', () {
    final actions = parse([
      action(),
      action(),
      action(mealType: 'lunch'),
      action(mealType: 'breakfast'),
      action(date: '2026-12-07'),
    ]);

    expect(
      [for (final a in actions) a.mealType],
      [
        'dinner',
        'lunch',
        'breakfast',
      ],
    );
  });

  test('a reply without actions still parses', () {
    final reply = AssistantService.parseReply(
      jsonEncode({
        'text': 'Chào bạn.',
        'allergyApplied': false,
        'suggestions': [],
      }),
      candidates: candidates,
      expiringSoon: const [],
      now: now,
    );

    expect(reply.actions, isEmpty);
  });

  test('the prompt gives today as an ISO date with the weekday', () {
    final prompt = AssistantService.buildSystemPrompt(const [], now);

    expect(prompt, contains('Hôm nay là thứ Bảy, mã ngày 2026-12-05.'));
  });
}
