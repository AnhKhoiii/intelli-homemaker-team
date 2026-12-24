import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/assistant_reply_mapper.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';

// covers: AC-2
void main() {
  protocol.UuidValue uuid(String value) => protocol.UuidValue.fromString(value);

  const recipeUuid = '018e0000-0000-7000-8000-0000000000a1';
  const foodUuid = '018e0000-0000-7000-8000-0000000000b1';
  const unitUuid = '018e0000-0000-7000-8000-0000000000c1';
  const baseUnitUuid = '018e0000-0000-7000-8000-0000000000c0';
  const convUuid = '018e0000-0000-7000-8000-0000000000d1';

  group('quotaStatusFrom', () {
    test('maps dailyLimit and remaining', () {
      final quota = quotaStatusFrom(
        protocol.AssistantQuota(dailyLimit: 20, remaining: 7),
      );
      expect(quota.dailyLimit, 20);
      expect(quota.remaining, 7);
      expect(quota.isExhausted, isFalse);
    });
  });

  group('mapMealSuggestions', () {
    test(
      'maps recipe details and filters missing items without foodItem id',
      () {
        final validFood = protocol.FoodItem(
          id: uuid(foodUuid),
          name: 'Cà chua',
        );
        final validUnit = protocol.MeasuringUnit(
          id: uuid(unitUuid),
          name: 'quả',
          baseUnitId: uuid(baseUnitUuid),
          scaleFactor: 1,
        );
        final suggestions = mapMealSuggestions([
          protocol.MealSuggestion(
            recipeId: uuid(recipeUuid),
            name: 'Trứng chiên cà chua',
            reason: 'Dùng cà chua sắp hết hạn',
            useSoon: ['Cà chua'],
            have: ['Trứng'],
            missing: ['Cà chua', 'Hành lá'],
            missingItems: [
              protocol.FoodItemInstance(
                foodItem: validFood,
                quantity: 2,
                measuringUnit: validUnit,
              ),
              protocol.FoodItemInstance(
                foodItem: protocol.FoodItem(id: null, name: 'Không mã'),
                quantity: 1,
              ),
              protocol.FoodItemInstance(
                foodItem: null,
                quantity: 1,
              ),
            ],
          ),
        ]);

        expect(suggestions, hasLength(1));
        final first = suggestions.single;
        expect(first.recipeId, recipeUuid);
        expect(first.name, 'Trứng chiên cà chua');
        expect(first.reason, 'Dùng cà chua sắp hết hạn');
        expect(first.useSoon, ['Cà chua']);
        expect(first.have, ['Trứng']);
        expect(first.missing, ['Cà chua', 'Hành lá']);
        expect(first.missingItems, hasLength(1));
        expect(first.missingItems.single.foodItemId, foodUuid);
        expect(first.missingItems.single.name, 'Cà chua');
        expect(first.missingItems.single.quantity, 2);
        expect(first.missingItems.single.unitId, unitUuid);
        expect(first.missingItems.single.unitName, 'quả');
      },
    );

    test('preserves null recipeId and null measuringUnit', () {
      final suggestions = mapMealSuggestions([
        protocol.MealSuggestion(
          recipeId: null,
          name: 'Món tự do',
          reason: 'Gợi ý nhanh',
          useSoon: const [],
          have: const [],
          missing: const ['Muối'],
          missingItems: [
            protocol.FoodItemInstance(
              foodItem: protocol.FoodItem(id: uuid(foodUuid), name: 'Muối'),
              quantity: 1,
              measuringUnit: null,
            ),
          ],
        ),
      ]);

      expect(suggestions.single.recipeId, isNull);
      expect(suggestions.single.missingItems.single.unitId, isNull);
      expect(suggestions.single.missingItems.single.unitName, isNull);
    });
  });

  group('conversationDetailFrom & conversationSummariesFrom', () {
    test('maps conversation messages with user and assistant roles', () {
      final detail = conversationDetailFrom(
        protocol.AssistantConversationView(
          id: uuid(convUuid),
          title: 'Bữa tối hôm nay',
          messages: [
            protocol.AssistantConversationMessage(
              conversationId: uuid(convUuid),
              role: protocol.AssistantRole.user,
              text: 'Hôm nay ăn gì?',
              suggestions: const [],
              allergyApplied: false,
              createdAt: DateTime.utc(2026, 12, 15, 10),
            ),
            protocol.AssistantConversationMessage(
              conversationId: uuid(convUuid),
              role: protocol.AssistantRole.assistant,
              text: 'Gợi ý canh chua.',
              suggestions: [
                protocol.MealSuggestion(
                  name: 'Canh chua',
                  reason: 'Thanh mát',
                  useSoon: const [],
                  have: const [],
                  missing: const [],
                  missingItems: const [],
                ),
              ],
              allergyApplied: true,
              createdAt: DateTime.utc(2026, 12, 15, 10, 1),
            ),
          ],
        ),
      );

      expect(detail.id, convUuid);
      expect(detail.title, 'Bữa tối hôm nay');
      expect(detail.messages, hasLength(2));
      expect(detail.messages[0].role, ChatRole.user);
      expect(detail.messages[0].text, 'Hôm nay ăn gì?');
      expect(detail.messages[0].allergyApplied, isFalse);
      expect(detail.messages[1].role, ChatRole.assistant);
      expect(detail.messages[1].suggestions.single.name, 'Canh chua');
      expect(detail.messages[1].allergyApplied, isTrue);
    });

    test('maps conversation summaries', () {
      final updatedAt = DateTime.utc(2026, 12, 15, 12, 30);
      final summaries = conversationSummariesFrom([
        protocol.AssistantConversationSummary(
          id: uuid(convUuid),
          title: 'Bữa trưa',
          updatedAt: updatedAt,
        ),
      ]);

      expect(summaries, hasLength(1));
      expect(summaries.single.id, convUuid);
      expect(summaries.single.title, 'Bữa trưa');
      expect(summaries.single.updatedAt, updatedAt);
    });
  });
}
