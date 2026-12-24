import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/chat_message.dart';
import '../../domain/quota_status.dart';

QuotaStatus quotaStatusFrom(protocol.AssistantQuota quota) =>
    QuotaStatus(dailyLimit: quota.dailyLimit, remaining: quota.remaining);

List<MealSuggestionView> mapMealSuggestions(
  List<protocol.MealSuggestion> suggestions,
) => [
  for (final s in suggestions)
    MealSuggestionView(
      recipeId: s.recipeId?.uuid,
      name: s.name,
      reason: s.reason,
      useSoon: s.useSoon,
      have: s.have,
      missing: s.missing,
      missingItems: [
        for (final item in s.missingItems)
          if (item.foodItem?.id != null)
            MissingItemView(
              foodItemId: item.foodItem!.id!.uuid,
              name: item.foodItem!.name,
              quantity: item.quantity,
              unitId: item.measuringUnit?.id?.uuid,
              unitName: item.measuringUnit?.name,
            ),
      ],
    ),
];

/// Đổi tin nhắn đã lưu của máy chủ sang tin nhắn của app. Thẻ đề xuất không
/// được lưu cùng cuộc trò chuyện.
ConversationDetail conversationDetailFrom(
  protocol.AssistantConversationView view,
) => ConversationDetail(
  id: view.id.uuid,
  title: view.title,
  messages: [
    for (final message in view.messages)
      ChatMessage(
        role: message.role == protocol.AssistantRole.user
            ? ChatRole.user
            : ChatRole.assistant,
        text: message.text,
        suggestions: mapMealSuggestions(message.suggestions),
        allergyApplied: message.allergyApplied,
      ),
  ],
);

List<ConversationSummary> conversationSummariesFrom(
  List<protocol.AssistantConversationSummary> rows,
) => [
  for (final row in rows)
    ConversationSummary(
      id: row.id.uuid,
      title: row.title,
      updatedAt: row.updatedAt,
    ),
];
