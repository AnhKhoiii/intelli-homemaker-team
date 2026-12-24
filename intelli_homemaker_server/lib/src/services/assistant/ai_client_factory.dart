import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/gemini_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/openai_chat_client.dart';
import 'package:serverpod/serverpod.dart';

/// Chọn dịch vụ AI từ `passwords.yaml`.
///
/// - `aiProvider`: `'gemini'` (mặc định) hoặc `'codex'` / `'openai'`. Tên lạ
///   vẫn dùng Gemini.
/// - Khi chọn `'codex'` / `'openai'`: đọc `codexApiKey` (hoặc `openaiApiKey`),
///   `codexModel` (hoặc `aiModel`, mặc định [codexModelId]),
///   `codexBaseUrl` (hoặc `openaiBaseUrl`, tùy chọn) và
///   `codexReasoningEffort` (tùy chọn, mặc định `'low'`).
/// - Khi chọn `'gemini'`: đọc `geminiApiKey` và `aiModel` (mặc định
///   [geminiModelId]).
///
/// Thiếu khóa hoặc URL sai thì trả `null`.
class AiClientFactory {
  const AiClientFactory._();

  static const String geminiModelId = 'gemini-3.5-flash-lite';
  static const String codexModelId = 'gpt-6-luna';
  static const String openAiHost = 'api.openai.com';

  static AiChatClient? forSession(Session session) =>
      fromPasswords(session.passwords);

  /// Nơi nhận dữ liệu hiện cấu hình, hoặc `null` khi cấu hình sai (URL không
  /// phải `http`/`https` hoặc không có host). Thiếu khóa API thì vẫn có nơi
  /// nhận.
  static AiRecipient? recipientFor(Session session) =>
      resolve(session.passwords)?.recipient;

  static AiChatClient? fromPasswords(Map<String, String> passwords) =>
      resolve(passwords)?.client;

  /// Đọc cấu hình một lần, trả cả nơi nhận lẫn client để thẻ đồng ý và nơi gửi
  /// thật không thể lệch nhau. `null` khi cấu hình sai.
  static AiResolution? resolve(Map<String, String> passwords) {
    final provider = (passwords['aiProvider'] ?? 'gemini').trim().toLowerCase();
    if (provider == 'codex' || provider == 'openai') {
      return _resolveOpenAi(passwords);
    }

    final apiKey = _firstNonEmpty([passwords['geminiApiKey']]);
    final model = _firstNonEmpty([passwords['aiModel']]) ?? geminiModelId;
    return AiResolution(
      recipient: AiRecipient(id: 'gemini', kind: AiRecipientKind.gemini),
      client: apiKey == null ? null : GeminiChatClient(apiKey, model: model),
    );
  }

  static AiResolution? _resolveOpenAi(Map<String, String> passwords) {
    final baseUrl = _firstNonEmpty([
      passwords['codexBaseUrl'],
      passwords['openaiBaseUrl'],
    ]);

    Uri? endpoint;
    var recipient = AiRecipient(id: 'openai', kind: AiRecipientKind.openai);
    if (baseUrl != null) {
      final Uri parsed;
      try {
        parsed = Uri.parse(baseUrl);
        endpoint = OpenAiChatClient.resolveEndpoint(baseUrl);
      } on FormatException {
        return null;
      }
      final scheme = parsed.scheme.toLowerCase();
      if ((scheme != 'http' && scheme != 'https') || parsed.host.isEmpty) {
        return null;
      }
      // Không dùng `authority`: nó có thể chứa tên và mật khẩu.
      final host = parsed.host.toLowerCase();
      if (host != openAiHost) {
        final defaultPort = scheme == 'https' ? 443 : 80;
        final shown = parsed.port == defaultPort
            ? host
            : '$host:${parsed.port}';
        recipient = AiRecipient(
          id: 'custom:$shown',
          kind: AiRecipientKind.custom,
          host: shown,
        );
      }
    }

    final apiKey = _firstNonEmpty([
      passwords['codexApiKey'],
      passwords['openaiApiKey'],
    ]);
    if (apiKey == null) return AiResolution(recipient: recipient);

    final model =
        _firstNonEmpty([passwords['codexModel'], passwords['aiModel']]) ??
        codexModelId;
    final reasoningEffort =
        _firstNonEmpty([passwords['codexReasoningEffort']]) ??
        OpenAiChatClient.defaultReasoningEffort;
    return AiResolution(
      recipient: recipient,
      client: OpenAiChatClient(
        apiKey,
        model: model,
        endpoint: endpoint,
        reasoningEffort: reasoningEffort,
      ),
    );
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}

/// Kết quả đọc cấu hình AI: nơi nhận dữ liệu và client dùng để gửi. `client`
/// là `null` khi thiếu khóa API.
class AiResolution {
  const AiResolution({required this.recipient, this.client});

  final AiRecipient recipient;
  final AiChatClient? client;
}
