import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/meal_plan_actions.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_response_schema.dart';
import 'package:test/test.dart';

/// Lớp giả cho một loại đề xuất, dùng để chứng minh thêm một lớp vào sổ là đủ.
class _FakeAction implements AssistantActionHandler {
  _FakeAction(this.type);

  @override
  final AssistantActionType type;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) => ParsedAction(
    AssistantAction(
      type: type,
      meal: placeholderMeal('món giả'),
      date: '',
    ),
  );
}

void main() {
  group('AssistantActionRegistry.standard', () {
    test('AC-3 has exactly one handler for every AssistantActionType', () {
      final types = [
        for (final h in AssistantActionRegistry.standard.handlers) h.type,
      ];
      expect(types, hasLength(AssistantActionType.values.length));
      expect(types.toSet(), AssistantActionType.values.toSet());
    });

    test('AC-3 keeps the order that is sent to the AI', () {
      expect(AssistantActionRegistry.standard.typeNames, [
        'addToMealPlan',
        'updateMealPlan',
        'deleteMealPlan',
        'createShoppingTask',
        'createFamilyTask',
        'updateTask',
        'deleteTask',
        'createRecipe',
        'updateRecipe',
        'deleteRecipe',
      ]);
    });

    test('handlerFor returns null for unknown or non text names', () {
      final registry = AssistantActionRegistry.standard;
      expect(registry.handlerFor('addToMealPlan'), isA<AddToMealPlanAction>());
      expect(registry.handlerFor('hackTheFridge'), isNull);
      expect(registry.handlerFor(null), isNull);
      expect(registry.handlerFor(42), isNull);
    });

    test('rejects two handlers for the same type', () {
      expect(
        () => AssistantActionRegistry([
          const AddToMealPlanAction(),
          const AddToMealPlanAction(),
        ]),
        throwsArgumentError,
      );
    });
  });

  test(
    'AC-3 a handler added to the registry reaches the parser and schema',
    () {
      final registry = AssistantActionRegistry([
        _FakeAction(AssistantActionType.deleteTask),
      ]);

      final enumValues =
          ((((AssistantResponseSchema(registry).finalRound['properties']!
                              as Map)['actions']!
                          as Map)['items']!
                      as Map)['properties']!
                  as Map)['type']!
              as Map;
      expect(enumValues['enum'], ['deleteTask']);

      final parsed = AssistantReplyParser(registry).parse(
        jsonEncode({
          'text': 'ok',
          'allergyApplied': false,
          'suggestions': [],
          'actions': [
            {'type': 'deleteTask'},
            {'type': 'addToMealPlan'},
          ],
        }),
        candidates: const [],
        expiringSoon: const [],
        userMessages: const [],
      );
      expect(parsed.reply.actions.map((a) => a.type), [
        AssistantActionType.deleteTask,
      ]);
    },
  );

  test(
    'AssistantResponseSchema omits maxItems so Gemini constrained decoding '
    'does not exceed state limit',
    () {
      void assertNoMaxItems(Object? node) {
        if (node is Map) {
          expect(node.containsKey('maxItems'), isFalse);
          for (final value in node.values) {
            assertNoMaxItems(value);
          }
        } else if (node is List) {
          for (final item in node) {
            assertNoMaxItems(item);
          }
        }
      }

      final schema = AssistantResponseSchema(AssistantActionRegistry.standard);
      assertNoMaxItems(schema.withFetch);
      assertNoMaxItems(schema.finalRound);
    },
  );
}
