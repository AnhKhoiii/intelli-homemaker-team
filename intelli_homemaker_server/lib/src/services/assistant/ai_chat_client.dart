import 'package:intelli_homemaker_server/src/generated/protocol.dart';

/// Lý do mô hình dừng trả lời.
enum AiStopReason { completed, truncated, blocked }

/// Kết quả một lượt gọi mô hình AI.
class AiChatResult {
  const AiChatResult({
    required this.text,
    required this.stopReason,
    this.inputTokens = 0,
    this.outputTokens = 0,
  });

  final String text;
  final AiStopReason stopReason;
  final int inputTokens;
  final int outputTokens;
}

/// Dịch vụ AI không dùng được (hết lượt thử, cấu hình sai, phản hồi hỏng).
///
/// Chỉ mang loại lỗi và mã HTTP, không bao giờ mang nội dung hỏi đáp hay khóa.
class AiUnavailableError implements Exception {
  const AiUnavailableError(this.reason, {this.statusCode});

  final String reason;
  final int? statusCode;

  @override
  String toString() =>
      'AiUnavailableError($reason${statusCode == null ? '' : ', HTTP $statusCode'})';
}

/// Đường nối tới nhà cung cấp AI. Test dùng bản giả.
///
/// Mọi client phải giữ các điều sau:
/// - Lỗi dịch vụ là [AiUnavailableError], chỉ mang loại lỗi và mã HTTP, không
///   bao giờ mang khóa API hay nội dung hỏi đáp.
/// - Bộ lọc an toàn chặn thì trả [AiStopReason.blocked], không ném lỗi.
/// - Câu trả lời bị cắt thì trả [AiStopReason.truncated].
/// - Luật hết giờ, thử lại và đổi mã lỗi HTTP nằm ở `AiHttpSender`, client chỉ
///   dựng thân yêu cầu và đọc phản hồi của dịch vụ mình.
abstract class AiChatClient {
  /// Có [responseSchema] (JSON Schema) thì [AiChatResult.text] là JSON theo
  /// khuôn đó.
  ///
  /// [timeout] là thời gian tối đa cho cả lượt gọi, kể cả thử lại.
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
    required Duration timeout,
    Map<String, Object?>? responseSchema,
  });
}
