import 'assistant_action.dart';
import 'fridge_proposal.dart';
import 'meal_suggestion.dart';
import 'quota_status.dart';

export 'assistant_action.dart';
export 'meal_suggestion.dart';

enum ChatRole { user, assistant }

/// Câu trả lời của trợ lý.
class AssistantAnswer {
  const AssistantAnswer({
    required this.text,
    this.suggestions = const [],
    this.allergyApplied = false,
    this.quota,
    this.fridgeProposal,
    this.conversationId,
    this.actions = const [],
  });

  /// Việc trợ lý đề xuất, chờ xác nhận.
  final List<AssistantActionView> actions;

  final FridgeProposal? fridgeProposal;
  final String text;
  final List<MealSuggestionView> suggestions;
  final bool allergyApplied;

  /// Lượt còn lại sau câu này. `null` khi chưa biết.
  final QuotaStatus? quota;

  /// Mã cuộc trò chuyện trên máy chủ.
  final String? conversationId;
}

/// Tóm tắt một cuộc trò chuyện để hiển thị trong danh sách.
class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
}

/// Chi tiết một cuộc trò chuyện khi mở lại.
class ConversationDetail {
  const ConversationDetail({
    required this.id,
    required this.title,
    required this.messages,
  });

  final String id;
  final String title;
  final List<ChatMessage> messages;
}

/// Một tin nhắn trong màn chat.
class ChatMessage {
  ChatMessage({
    required this.role,
    required this.text,
    this.suggestions = const [],
    this.allergyApplied = false,
    this.fridgeProposal,
    this.actions = const [],
  });

  /// Việc trợ lý đề xuất kèm tin này.
  final List<AssistantActionView> actions;

  /// Thẻ cập nhật tủ đi kèm tin của trợ lý.
  final FridgeProposal? fridgeProposal;

  final ChatRole role;
  final String text;

  /// Thẻ món đi kèm tin của trợ lý.
  final List<MealSuggestionView> suggestions;

  /// Trợ lý đã tránh nguyên liệu người dùng nói tới.
  final bool allergyApplied;

  /// Câu báo lỗi khi câu hỏi này chưa được trả lời.
  String? error;

  /// Có thể gửi lại câu hỏi này.
  bool canRetry = false;
}
