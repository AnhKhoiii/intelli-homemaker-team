import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';

/// Gọi OpenAI / Codex qua Responses API (ví dụ model `gpt-6-luna`).
///
/// Gửi `store: false` để không lưu lịch sử phía nhà cung cấp. Khóa API chỉ đi
/// trong header `Authorization: Bearer ...` và không bao giờ lọt vào lỗi/log.
class OpenAiChatClient implements AiChatClient {
  OpenAiChatClient(
    this._apiKey, {
    required this.model,
    Uri? endpoint,
    this.reasoningEffort = defaultReasoningEffort,
    this._httpClient,
    this.attemptTimeout = const Duration(seconds: 30),
    this.totalTimeout = const Duration(seconds: 45),
    this.retryDelay = const Duration(seconds: 1),
  }) : endpoint = endpoint ?? defaultEndpoint;

  static final Uri defaultEndpoint = Uri.parse(
    'https://api.openai.com/v1/responses',
  );

  /// Đủ cho câu trả lời 2000 ký tự cùng gợi ý, thẻ tủ lạnh và đề xuất.
  static const int maxOutputTokens = 3000;
  static const String defaultReasoningEffort = 'low';

  static const Set<String> _blockedCodes = {
    'content_filter',
    'safety',
    'policy_violation',
  };

  /// Chuẩn hóa URL cấu hình: chấp nhận cả base URL (`/v1`) lẫn URL đầy đủ
  /// (`/v1/responses`).
  static Uri resolveEndpoint(String rawUrl) {
    final trimmed = rawUrl.trim();
    final parsed = Uri.parse(trimmed);
    final path = parsed.path;
    if (path.endsWith('/responses') || path.endsWith('/responses/')) {
      return parsed;
    }
    final normalizedPath = path.endsWith('/')
        ? '${path}responses'
        : '$path/responses';
    return parsed.replace(path: normalizedPath);
  }

  /// Chuyển đổi JSON Schema nội bộ sang dạng tương thích strict mode của
  /// OpenAI Responses API:
  /// - Mọi object có `additionalProperties: false`.
  /// - Nullable object (`type: ['object', 'null']`) đổi sang `anyOf`.
  /// - Bỏ `maxItems` (server tự kiểm tra giới hạn mảng).
  static Map<String, Object?> normalizeStrictSchema(
    Map<String, Object?> schema,
  ) {
    return _normalizeNode(schema);
  }

  static Map<String, Object?> _normalizeNode(Map<Object?, Object?> raw) {
    final type = raw['type'];
    if (type is List && type.contains('object') && type.contains('null')) {
      final objectBranch = <String, Object?>{'type': 'object'};
      for (final entry in raw.entries) {
        final key = entry.key;
        if (key is! String || key == 'type' || key == 'maxItems') continue;
        objectBranch[key] = _normalizeValue(key, entry.value);
      }
      objectBranch['additionalProperties'] = false;
      return {
        'anyOf': [
          objectBranch,
          {'type': 'null'},
        ],
      };
    }

    final result = <String, Object?>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      if (key is! String || key == 'maxItems') continue;
      result[key] = _normalizeValue(key, entry.value);
    }

    if (result['type'] == 'object' &&
        !result.containsKey('additionalProperties')) {
      result['additionalProperties'] = false;
    }
    return result;
  }

  static Object? _normalizeValue(String key, Object? value) {
    if (key == 'properties' && value is Map) {
      return {
        for (final entry in value.entries)
          if (entry.key is String)
            entry.key as String: entry.value is Map
                ? _normalizeNode(entry.value as Map<Object?, Object?>)
                : entry.value,
      };
    }
    if (key == 'items' && value is Map) {
      return _normalizeNode(value);
    }
    if (key == 'anyOf' && value is List) {
      return [
        for (final item in value) item is Map ? _normalizeNode(item) : item,
      ];
    }
    return value;
  }

  final String _apiKey;
  final String model;
  final Uri endpoint;
  final String reasoningEffort;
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
      'instructions': system,
      'input': [
        for (final message in messages)
          {
            'role': message.role == AssistantRole.user ? 'user' : 'assistant',
            'content': message.text,
          },
      ],
      'max_output_tokens': maxOutputTokens,
      if (reasoningEffort.isNotEmpty) 'reasoning': {'effort': reasoningEffort},
      if (responseSchema != null)
        'text': {
          'format': {
            'type': 'json_schema',
            'name': 'assistant_reply',
            'strict': true,
            'schema': normalizeStrictSchema(responseSchema),
          },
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
              'authorization': 'Bearer $_apiKey',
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
    final inputTokens = _tokens(usage, 'input_tokens');
    final outputTokens = _tokens(usage, 'output_tokens');

    AiChatResult result(String text, AiStopReason reason) => AiChatResult(
      text: text,
      stopReason: reason,
      inputTokens: inputTokens,
      outputTokens: outputTokens,
    );

    final status = json['status'];
    if (status == 'failed') {
      final error = json['error'];
      if (error is Map && _blockedCodes.contains(error['code'])) {
        return result('', AiStopReason.blocked);
      }
      throw const AiUnavailableError('failed', statusCode: 200);
    }

    if (status == 'incomplete') {
      final details = json['incomplete_details'];
      if (details is Map && _blockedCodes.contains(details['reason'])) {
        return result('', AiStopReason.blocked);
      }
    }

    if (_hasRefusal(json)) {
      return result('', AiStopReason.blocked);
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

  bool _hasRefusal(Map<String, dynamic> json) {
    final output = json['output'];
    if (output is! List) return false;
    for (final item in output) {
      if (item is! Map || item['type'] != 'message') continue;
      final content = item['content'];
      if (content is! List) continue;
      for (final block in content) {
        if (block is Map && block['type'] == 'refusal') return true;
      }
    }
    return false;
  }

  String _outputText(Map<String, dynamic> json) {
    final shortcut = json['output_text'];
    if (shortcut is String) return shortcut;

    final output = json['output'];
    if (output is! List) return '';
    final buffer = StringBuffer();
    for (final item in output) {
      if (item is! Map || item['type'] != 'message') continue;
      final content = item['content'];
      if (content is! List) continue;
      for (final block in content) {
        if (block is Map &&
            block['type'] == 'output_text' &&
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
