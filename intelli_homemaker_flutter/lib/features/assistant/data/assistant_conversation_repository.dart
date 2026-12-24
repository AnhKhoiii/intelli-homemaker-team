import '../domain/chat_message.dart';

/// Lịch sử trò chuyện do máy chủ giữ. Lỗi được ném dưới dạng `AssistantFailure`.
abstract interface class AssistantConversationRepository {
  /// Danh sách cuộc trò chuyện của gia đình đang chọn, mới nhất trước.
  Future<List<ConversationSummary>> listConversations();

  /// Tải lại toàn bộ tin nhắn của một cuộc trò chuyện.
  Future<ConversationDetail> loadConversation(String id);

  /// Xóa một cuộc trò chuyện.
  Future<void> deleteConversation(String id);
}
