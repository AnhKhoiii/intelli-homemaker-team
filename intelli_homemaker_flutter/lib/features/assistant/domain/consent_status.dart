/// Loại nơi nhận dữ liệu của trợ lý, do máy chủ cấu hình.
enum AssistantRecipientKind { gemini, openai, custom }

/// Nơi máy chủ gửi dữ liệu gia đình khi người dùng hỏi trợ lý.
class AssistantRecipient {
  const AssistantRecipient({required this.id, required this.kind, this.host});

  /// Giá trị app gửi lại khi đồng ý, để máy chủ biết người dùng đã xem thẻ nào.
  final String id;
  final AssistantRecipientKind kind;

  /// Tên máy chủ, chỉ có với [AssistantRecipientKind.custom].
  final String? host;

  static const AssistantRecipient gemini = AssistantRecipient(
    id: 'gemini',
    kind: AssistantRecipientKind.gemini,
  );
}

/// Người dùng đã đồng ý chưa, và dữ liệu đang được gửi cho ai.
class ConsentStatus {
  const ConsentStatus({required this.granted, required this.recipient});

  final bool granted;
  final AssistantRecipient recipient;
}
