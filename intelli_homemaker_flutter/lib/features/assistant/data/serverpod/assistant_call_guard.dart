import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/assistant_failure.dart';

/// Chạy một lời gọi tới máy chủ và đổi mọi lỗi thành [AssistantFailure], để
/// lỗi gốc của Serverpod không lộ ra ngoài tầng `data/`. Lỗi luôn đi qua
/// `Future`, không bao giờ ném ngay lúc gọi.
Future<T> guardAssistantCall<T>(Future<T> Function() run) async {
  try {
    return await run();
  } on AssistantFailure {
    rethrow;
  } on protocol.AssistantException catch (e) {
    throw mapAssistantException(e);
  } catch (_) {
    throw const AssistantFailure(AssistantFailureKind.unavailable);
  }
}

AssistantFailure mapAssistantException(protocol.AssistantException e) =>
    switch (e.code) {
      protocol.AssistantErrorCode.consentRequired => AssistantFailure(
        AssistantFailureKind.consentRequired,
        e.message,
      ),
      protocol.AssistantErrorCode.recipientChanged => const AssistantFailure(
        AssistantFailureKind.recipientChanged,
        AssistantFailure.recipientChangedMessage,
      ),
      protocol.AssistantErrorCode.notMember => const AssistantFailure(
        AssistantFailureKind.notMember,
        AssistantFailure.notMemberMessage,
      ),
      protocol.AssistantErrorCode.invalidInput => AssistantFailure(
        AssistantFailureKind.invalidInput,
        e.message,
      ),
      protocol.AssistantErrorCode.quotaExceeded => AssistantFailure(
        AssistantFailureKind.quotaExceeded,
        e.message,
      ),
      protocol.AssistantErrorCode.conversationNotFound => AssistantFailure(
        AssistantFailureKind.conversationNotFound,
        e.message,
      ),
      protocol.AssistantErrorCode.aiUnavailable => const AssistantFailure(
        AssistantFailureKind.unavailable,
      ),
    };

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Đọc mã cuộc trò chuyện dạng chữ. Sai dạng thì là `conversationNotFound`.
/// `UuidValue.fromString` không tự kiểm dạng nên phải kiểm ở đây.
protocol.UuidValue parseConversationId(String id) {
  if (!_uuidPattern.hasMatch(id)) {
    throw const AssistantFailure(
      AssistantFailureKind.conversationNotFound,
      AssistantFailure.conversationNotFoundMessage,
    );
  }
  return protocol.UuidValue.fromString(id);
}

/// Gia đình đang chọn, hoặc `notMember` khi chưa chọn.
protocol.UuidValue requireActiveFamily(
  protocol.UuidValue? Function() provider,
) {
  final familyId = provider();
  if (familyId == null) {
    throw const AssistantFailure(
      AssistantFailureKind.notMember,
      AssistantFailure.notMemberMessage,
    );
  }
  return familyId;
}
