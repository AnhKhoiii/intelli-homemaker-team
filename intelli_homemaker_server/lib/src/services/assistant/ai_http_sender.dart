import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';

/// Gửi một yêu cầu HTTP tới dịch vụ AI: hết giờ, thử lại một lần và đổi mã
/// lỗi HTTP thành [AiUnavailableError]. Luật này dùng chung cho mọi client.
///
/// Lỗi chỉ mang loại lỗi và mã HTTP, không bao giờ mang thông điệp gốc, nội
/// dung phản hồi hay khóa API.
class AiHttpSender {
  AiHttpSender({
    this._httpClient,
    this.attemptTimeout = defaultAttemptTimeout,
    this.totalTimeout = defaultTotalTimeout,
    this.retryDelay = defaultRetryDelay,
  });

  static const Duration defaultAttemptTimeout = Duration(seconds: 30);
  static const Duration defaultTotalTimeout = Duration(seconds: 45);
  static const Duration defaultRetryDelay = Duration(seconds: 1);

  final http.Client? _httpClient;
  final Duration attemptTimeout;
  final Duration totalTimeout;
  final Duration retryDelay;

  /// Gửi [body] tới [endpoint].
  ///
  /// [blockedCodes] là mã lỗi dạng chữ của từng dịch vụ (không phải mã HTTP)
  /// cho biết bộ lọc an toàn đã chặn. [parse] đọc phản hồi 200.
  ///
  /// Tổng thời gian là số nhỏ hơn giữa [totalTimeout] và [timeout], tính cả
  /// thời gian nghỉ. Mỗi lần gọi được chờ tối đa phần còn lại, và không quá
  /// [attemptTimeout]. Phần còn lại không đủ một lần nghỉ thì không thử lại.
  /// `http.Client` do sender tạo thì sender đóng, client được truyền vào thì
  /// không.
  Future<AiChatResult> post({
    required Uri endpoint,
    required Map<String, String> headers,
    required String body,
    required Set<String> blockedCodes,
    required Duration timeout,
    required AiChatResult Function(Map<String, dynamic> json) parse,
  }) async {
    final total = timeout < totalTimeout ? timeout : totalTimeout;
    final client = _httpClient ?? http.Client();
    Future<AiChatResult> attempt(Duration timeout) => _attempt(
      client,
      endpoint: endpoint,
      headers: headers,
      body: body,
      blockedCodes: blockedCodes,
      parse: parse,
      timeout: timeout,
    );

    try {
      final elapsed = Stopwatch()..start();
      try {
        return await attempt(
          total < attemptTimeout ? total : attemptTimeout,
        );
      } on _RetryableError catch (e) {
        // Không đủ thời gian cho một lần nghỉ thì thử lại cũng vô ích.
        if (total - elapsed.elapsed <= retryDelay) throw e.error;
        await Future<void>.delayed(retryDelay);
      }

      var remaining = total - elapsed.elapsed;
      if (remaining > attemptTimeout) remaining = attemptTimeout;
      if (remaining <= Duration.zero) {
        throw const AiUnavailableError('timeout');
      }
      try {
        return await attempt(remaining);
      } on _RetryableError catch (e) {
        throw e.error;
      }
    } finally {
      if (_httpClient == null) client.close();
    }
  }

  Future<AiChatResult> _attempt(
    http.Client client, {
    required Uri endpoint,
    required Map<String, String> headers,
    required String body,
    required Set<String> blockedCodes,
    required AiChatResult Function(Map<String, dynamic> json) parse,
    required Duration timeout,
  }) async {
    final http.Response response;
    try {
      response = await client
          .post(endpoint, headers: headers, body: body)
          .timeout(timeout);
    } on TimeoutException {
      throw const _RetryableError(AiUnavailableError('timeout'));
    } on Exception {
      // Không đưa thông điệp gốc vào lỗi để tránh lọt nội dung vào log.
      throw const _RetryableError(AiUnavailableError('network'));
    }

    final status = response.statusCode;
    if (status == 200) return parse(_decode(response));

    if (status == 429 || (status >= 500 && status < 600)) {
      throw _RetryableError(AiUnavailableError('http', statusCode: status));
    }
    if (status == 400 && _isBlockedError(response, blockedCodes)) {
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

  bool _isBlockedError(http.Response response, Set<String> blockedCodes) {
    try {
      final error = _decode(response)['error'];
      return error is Map && blockedCodes.contains(error['code']);
    } on AiUnavailableError {
      return false;
    }
  }
}

/// Số token trong `usage[key]`, `0` khi thiếu hoặc sai kiểu.
int readTokens(Object? usage, String key) {
  if (usage is! Map) return 0;
  final value = usage[key];
  return value is int ? value : 0;
}

class _RetryableError implements Exception {
  const _RetryableError(this.error);

  final AiUnavailableError error;
}
