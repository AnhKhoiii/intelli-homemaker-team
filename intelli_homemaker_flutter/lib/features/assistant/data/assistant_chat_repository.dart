import '../domain/chat_message.dart';
import '../domain/quota_status.dart';

/// Hỏi trợ lý và đọc số lượt còn lại. Lỗi được ném dưới dạng `AssistantFailure`.
abstract interface class AssistantChatRepository {
  /// Lượt hỏi còn lại trong ngày.
  Future<QuotaStatus> getQuota();

  /// Gửi [question] trong cuộc trò chuyện [conversationId] (hoặc tạo mới nếu
  /// `null`), trả về câu trả lời. [recentRecipeIds] là công thức của các thẻ
  /// món đang hiện, mới nhất trước.
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  });
}
