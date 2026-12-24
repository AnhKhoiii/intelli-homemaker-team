// Hạn chung của một câu hỏi tới `AiHttpSender` (AC-5 của spec 0009).
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_http_sender.dart';
import 'package:test/test.dart';

http.Response _ok() => http.Response(
  jsonEncode({'ok': true}),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

AiChatResult _parse(Map<String, dynamic> json) =>
    const AiChatResult(text: 'xong', stopReason: AiStopReason.completed);

Future<AiChatResult> _post(
  AiHttpSender sender, {
  required Duration timeout,
}) => sender.post(
  endpoint: Uri.parse('https://example.test/v1'),
  headers: const {},
  body: '{}',
  blockedCodes: const {},
  timeout: timeout,
  parse: _parse,
);

void main() {
  test(
    'AC-5: a short timeout stops the first attempt before attemptTimeout',
    () async {
      var requests = 0;
      final sender = AiHttpSender(
        httpClient: MockClient((_) async {
          requests++;
          await Future<void>.delayed(const Duration(seconds: 5));
          return _ok();
        }),
        retryDelay: Duration.zero,
      );

      final watch = Stopwatch()..start();
      await expectLater(
        _post(sender, timeout: const Duration(milliseconds: 100)),
        throwsA(
          isA<AiUnavailableError>().having(
            (e) => e.reason,
            'reason',
            'timeout',
          ),
        ),
      );

      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
      expect(requests, 1, reason: 'không còn thời gian để thử lại');
    },
  );

  test('AC-5: no retry when the time left cannot cover the pause', () async {
    var requests = 0;
    final sender = AiHttpSender(
      httpClient: MockClient((_) async {
        requests++;
        return http.Response('', 503);
      }),
      retryDelay: const Duration(seconds: 2),
    );

    await expectLater(
      _post(sender, timeout: const Duration(seconds: 1)),
      throwsA(
        isA<AiUnavailableError>().having((e) => e.statusCode, 'status', 503),
      ),
    );
    expect(requests, 1);
  });

  test('AC-5: with enough time a 503 is still retried once', () async {
    var requests = 0;
    final sender = AiHttpSender(
      httpClient: MockClient((_) async {
        requests++;
        return requests == 1 ? http.Response('', 503) : _ok();
      }),
      retryDelay: const Duration(milliseconds: 10),
    );

    final result = await _post(sender, timeout: const Duration(seconds: 10));

    expect(result.text, 'xong');
    expect(requests, 2);
  });
}
