enum AssistantFailureKind {
  consentRequired,
  recipientChanged,
  notMember,
  invalidInput,
  quotaExceeded,
  conversationNotFound,
  unavailable,
}

/// Lỗi của trợ lý, kèm câu tiếng Việt hiển thị được.
class AssistantFailure implements Exception {
  const AssistantFailure(this.kind, [this.message = unavailableMessage]);

  /// Gia đình đã đổi sau khi mở màn chat.
  const AssistantFailure.familyChanged()
    : this(AssistantFailureKind.notMember, familyChangedMessage);

  static const String unavailableMessage =
      'Trợ lý đang bận hoặc mất kết nối. Bạn thử lại nhé.';
  static const String recipientChangedMessage =
      'Dịch vụ AI vừa thay đổi. Bạn xem lại thông tin trước khi đồng ý nhé.';
  static const String notMemberMessage =
      'Bạn không còn là thành viên của gia đình này.';
  static const String conversationNotFoundMessage =
      'Cuộc trò chuyện không tồn tại hoặc đã bị xóa.';

  static const String mealPlanFailedMessage =
      'Chưa thêm được vào lịch ăn. Bạn thử lại nhé.';
  static const String mealPlanUpdateFailedMessage =
      'Chưa cập nhật được lịch ăn. Bạn thử lại nhé.';
  static const String mealPlanEntryChangedMessage =
      'Bữa ăn này vừa thay đổi. Bạn hỏi lại trợ lý nhé.';
  static const String mealPlanDeleteFailedMessage =
      'Chưa xóa được lịch ăn. Bạn thử lại nhé.';
  static const String taskUpdateFailedMessage =
      'Chưa cập nhật được công việc. Bạn thử lại nhé.';
  static const String taskDeleteFailedMessage =
      'Chưa xóa được công việc. Bạn thử lại nhé.';
  static const String recipeCreateFailedMessage =
      'Chưa lưu được công thức. Bạn thử lại nhé.';
  static const String recipeUpdateFailedMessage =
      'Chưa cập nhật được công thức. Bạn thử lại nhé.';
  static const String recipeDeleteFailedMessage =
      'Chưa xóa được công thức. Bạn thử lại nhé.';
  static const String familyChangedMessage =
      'Bạn đã đổi gia đình. Mở lại trợ lý để hỏi về gia đình mới nhé.';

  final AssistantFailureKind kind;
  final String message;
}
