import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_http_sender.dart';

/// Gọi Google Gemini qua Interactions API.
///
/// Gửi `store: false` để Google không giữ lại cuộc trao đổi dưới dạng
/// interaction. Khóa API chỉ đi trong header.
class GeminiChatClient implements AiChatClient {
  GeminiChatClient(
    this._apiKey, {
    required this.model,
    http.Client? httpClient,
    Duration attemptTimeout = AiHttpSender.defaultAttemptTimeout,
    Duration totalTimeout = AiHttpSender.defaultTotalTimeout,
    Duration retryDelay = AiHttpSender.defaultRetryDelay,
  }) : _sender = AiHttpSender(
         httpClient: httpClient,
         attemptTimeout: attemptTimeout,
         totalTimeout: totalTimeout,
         retryDelay: retryDelay,
       );

  static final Uri endpoint = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/interactions',
  );

  /// Đủ cho câu trả lời 2000 ký tự cùng gợi ý, thẻ tủ lạnh và đề xuất.
  static const int maxOutputTokens = 6000;
  static const String thinkingLevel = 'minimal';

  /// Mã lỗi Gemini trả (HTTP 400) khi bộ lọc an toàn chặn.
  static const Set<String> _blockedCodes = {
    'safety',
    'jailbreak',
    'prohibited_content',
    'blocklist',
  };

  final String _apiKey;
  final String model;
  final AiHttpSender _sender;

  @override
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
    required Duration timeout,
    Map<String, Object?>? responseSchema,
  }) async {
    final body = jsonEncode({
      'model': model,
      'store': false,
      'system_instruction': system,
      'input': [
        for (final message in messages)
          {
            'type': message.role == AssistantRole.user
                ? 'user_input'
                : 'model_output',
            'content': [
              {'type': 'text', 'text': message.text},
            ],
          },
      ],
      'generation_config': {
        'max_output_tokens': maxOutputTokens,
        'thinking_level': thinkingLevel,
      },
      if (responseSchema != null)
        'response_format': {
          'type': 'text',
          'mime_type': 'application/json',
          'schema': responseSchema,
        },
    });

    return _sender.post(
      endpoint: endpoint,
      headers: {
        'content-type': 'application/json',
        'x-goog-api-key': _apiKey,
        'Api-Revision': '2026-05-20',
      },
      body: body,
      blockedCodes: _blockedCodes,
      timeout: timeout,
      parse: _parse,
    );
  }

  AiChatResult _parse(Map<String, dynamic> json) {
    final usage = json['usage'];
    final inputTokens = readTokens(usage, 'total_input_tokens');
    final outputTokens = readTokens(usage, 'total_output_tokens');

    AiChatResult result(String text, AiStopReason reason) => AiChatResult(
      text: text,
      stopReason: reason,
      inputTokens: inputTokens,
      outputTokens: outputTokens,
    );

    final status = json['status'];
    if (status == 'failed') {
      final errors = json['errors'];
      if (errors is List &&
          errors.any((e) => e is Map && _blockedCodes.contains(e['code']))) {
        return result('', AiStopReason.blocked);
      }
      throw const AiUnavailableError('failed', statusCode: 200);
    }

    final text = _outputText(json).trim();
    if (text.isEmpty) {
      throw const AiUnavailableError('empty_response', statusCode: 200);
    }
    return result(
      text,
      status == 'incomplete' ? AiStopReason.truncated : AiStopReason.completed,
    );
  }

  /// Nối chữ của các bước `model_output` đứng sau lượt người dùng cuối cùng.
  String _outputText(Map<String, dynamic> json) {
    final shortcut = json['output_text'];
    if (shortcut is String) return shortcut;

    final steps = json['steps'];
    if (steps is! List) return '';
    final lastInput = steps.lastIndexWhere(
      (s) => s is Map && s['type'] == 'user_input',
    );
    final buffer = StringBuffer();
    for (final step in steps.skip(lastInput + 1)) {
      if (step is! Map || step['type'] != 'model_output') continue;
      final content = step['content'];
      if (content is! List) continue;
      for (final block in content) {
        if (block is Map &&
            block['type'] == 'text' &&
            block['text'] is String) {
          buffer.write(block['text']);
        }
      }
    }
    return buffer.toString();
  }
}
