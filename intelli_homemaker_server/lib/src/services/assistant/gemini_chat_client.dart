import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';

/// Gọi Google Gemini qua Interactions API.
///
/// Gửi `store: false` để Google không giữ lại cuộc trao đổi dưới dạng
/// interaction. Khóa API chỉ đi trong header.
class GeminiChatClient implements AiChatClient {
  GeminiChatClient(
    this._apiKey, {
    required this.model,
    this._httpClient,
    this.attemptTimeout = const Duration(seconds: 30),
    this.totalTimeout = const Duration(seconds: 45),
    this.retryDelay = const Duration(seconds: 1),
  });

  static final Uri endpoint = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/interactions',
  );

  /// Đủ cho câu trả lời 2000 ký tự cùng gợi ý, thẻ tủ lạnh và đề xuất.
  static const int maxOutputTokens = 3000;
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
  final http.Client? _httpClient;
  final Duration attemptTimeout;
  final Duration totalTimeout;
  final Duration retryDelay;

  @override
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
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

    final client = _httpClient ?? http.Client();
    try {
      final elapsed = Stopwatch()..start();
      try {
        return await _attempt(client, body, attemptTimeout);
      } on _RetryableError {
        await Future<void>.delayed(retryDelay);
      }

      var remaining = totalTimeout - elapsed.elapsed;
      if (remaining > attemptTimeout) remaining = attemptTimeout;
      if (remaining <= Duration.zero) {
        throw const AiUnavailableError('timeout');
      }
      try {
        return await _attempt(client, body, remaining);
      } on _RetryableError catch (e) {
        throw e.error;
      }
    } finally {
      if (_httpClient == null) client.close();
    }
  }

  Future<AiChatResult> _attempt(
    http.Client client,
    String body,
    Duration timeout,
  ) async {
    final http.Response response;
    try {
      response = await client
          .post(
            endpoint,
            headers: {
              'content-type': 'application/json',
              'x-goog-api-key': _apiKey,
              'Api-Revision': '2026-05-20',
            },
            body: body,
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const _RetryableError(AiUnavailableError('timeout'));
    } on Exception {
      // Không đưa thông điệp gốc vào lỗi để tránh lọt nội dung vào log.
      throw const _RetryableError(AiUnavailableError('network'));
    }

    final status = response.statusCode;
    if (status == 200) return _parse(_decode(response));

    if (status == 429 || (status >= 500 && status < 600)) {
      throw _RetryableError(AiUnavailableError('http', statusCode: status));
    }
    if (status == 400 && _isBlockedError(response)) {
      return const AiChatResult(text: '', stopReason: AiStopReason.blocked);
    }
    throw AiUnavailableError('http', statusCode: status);
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is Map<String, dynamic>) return json;
    } on FormatException {
      // Rơi xuống lỗi bên dưới.
    }
    throw AiUnavailableError('bad_response', statusCode: response.statusCode);
  }

  bool _isBlockedError(http.Response response) {
    try {
      final error = _decode(response)['error'];
      return error is Map && _blockedCodes.contains(error['code']);
    } on AiUnavailableError {
      return false;
    }
  }

  AiChatResult _parse(Map<String, dynamic> json) {
    final usage = json['usage'];
    final inputTokens = _tokens(usage, 'total_input_tokens');
    final outputTokens = _tokens(usage, 'total_output_tokens');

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

  int _tokens(Object? usage, String key) {
    if (usage is! Map) return 0;
    final value = usage[key];
    return value is int ? value : 0;
  }
}

class _RetryableError implements Exception {
  const _RetryableError(this.error);

  final AiUnavailableError error;
}
