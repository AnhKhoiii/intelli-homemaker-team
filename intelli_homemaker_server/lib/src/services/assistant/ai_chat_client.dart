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
abstract class AiChatClient {
  /// Có [responseSchema] (JSON Schema) thì [AiChatResult.text] là JSON theo
  /// khuôn đó.
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
    Map<String, Object?>? responseSchema,
  });
}
