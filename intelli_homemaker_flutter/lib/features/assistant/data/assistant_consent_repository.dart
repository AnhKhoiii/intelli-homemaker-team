import '../domain/consent_status.dart';

/// Sự đồng ý chia sẻ dữ liệu với AI. Lỗi được ném dưới dạng `AssistantFailure`.
abstract interface class AssistantConsentRepository {
  Future<ConsentStatus> getConsentStatus();

  /// Đồng ý gửi dữ liệu tới [recipientId], là nơi nhận trên thẻ đang hiện.
  /// Nơi nhận đã đổi thì ném `AssistantFailure` loại `recipientChanged`.
  Future<void> giveConsent(String recipientId);

  /// Rút đồng ý. Máy chủ xóa luôn lịch sử trò chuyện.
  Future<void> revokeConsent();
}
