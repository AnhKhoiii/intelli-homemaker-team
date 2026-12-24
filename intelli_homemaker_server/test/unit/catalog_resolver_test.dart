import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/catalog_resolver.dart';
import 'package:serverpod/serverpod.dart' show Uuid;
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 5, 3);
  final tomato = FoodItem(id: const Uuid().v7obj(), name: 'Cà chua');
  final unitId = const Uuid().v7obj();
  final gram = MeasuringUnit(
    id: unitId,
    name: 'g',
    baseUnitId: unitId,
    scaleFactor: 1,
  );
  const resolver = CatalogResolver();

  Map<String, Object?> draftAction(int position) => {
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
      'name': 'Canh $position',
      'description': null,
      'mealType': 'dinner',
      'prepTimeMinutes': 10,
      'servings': 2,
      'ingredients': [
        {'name': 'cà chua', 'quantity': 200, 'unit': 'g'},
        {'name': 'Rau lạ', 'quantity': 1.5, 'unit': 'bó'},
      ],
      'steps': ['Nấu'],
    },
  };

  ParsedReply parse(List<Map<String, Object?>> actions) =>
      AssistantReplyParser(AssistantActionRegistry.standard).parse(
        jsonEncode({
          'text': 'ok',
          'allergyApplied': false,
          'suggestions': [],
          'actions': actions,
        }),
        candidates: const [],
        expiringSoon: const [],
        userMessages: const [],
        now: now,
      );

  test('AC-4 matched and unmatched draft ingredients are split', () {
    final parsed = parse([draftAction(1)]);
    expect(resolver.needsCatalog(parsed), isTrue);

    final reply = resolver.resolve(parsed, catalog: [tomato], units: [gram]);

    final draft = reply.actions.single.recipeDraft!;
    expect(draft.ingredients.single.foodItem, tomato);
    expect(draft.ingredients.single.quantity, 200);
    expect(draft.ingredients.single.measuringUnit, gram);
    expect(draft.unmatchedIngredients, ['1,5 bó Rau lạ']);
  });

  test('AC-4 the draft in second position is filled in that position', () {
    final parsed = parse([
      {
        'type': 'createShoppingTask',
        'ref': null,
        'targetRef': null,
        'name': 'Canh',
        'title': null,
        'description': null,
        'missing': ['Cà chua'],
        'date': '2026-12-06',
        'mealType': '',
        'isCompleted': null,
        'recipeDraft': null,
      },
      draftAction(2),
    ]);

    final reply = resolver.resolve(parsed, catalog: [tomato], units: [gram]);

    expect(reply.actions[0].meal.missingItems.single.foodItem, tomato);
    expect(reply.actions[0].recipeDraft, isNull);
    expect(reply.actions[1].recipeDraft!.name, 'Canh 2');
    expect(reply.actions[1].recipeDraft!.ingredients, hasLength(1));
  });

  test('a reply that needs nothing is returned as is', () {
    final parsed = parse(const []);
    expect(resolver.needsCatalog(parsed), isFalse);
    expect(
      identical(
        resolver.resolve(parsed, catalog: const [], units: const []),
        parsed.reply,
      ),
      isTrue,
    );
  });
}
