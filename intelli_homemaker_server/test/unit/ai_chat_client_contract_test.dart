// Bộ test chung cho mọi `AiChatClient`: cùng một luật hết giờ, thử lại và đổi
// mã lỗi HTTP (AC-6 của spec 0007).
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/gemini_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/openai_chat_client.dart';
import 'package:test/test.dart';

const _secretKey = 'khoa-bi-mat-123';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Cách một dịch vụ dựng client và các phản hồi mẫu của nó.
class _Provider {
  const _Provider({
    required this.name,
    required this.make,
    required this.completed,
    required this.truncated,
    required this.blockedByStatus,
    required this.blockedError,
  });

  final String name;
  final AiChatClient Function(http.Client client, {Duration? attempt}) make;
  final Object Function(String text) completed;
  final Object Function(String text) truncated;
  final Object blockedByStatus;
  final Object blockedError;
}

final _providers = [
  _Provider(
    name: 'Gemini',
    make: (client, {attempt}) => GeminiChatClient(
      _secretKey,
      model: 'm',
      httpClient: client,
      retryDelay: Duration.zero,
      attemptTimeout: attempt ?? const Duration(seconds: 30),
    ),
    completed: (text) => {
      'status': 'completed',
      'steps': [
        {
          'type': 'model_output',
          'content': [
            {'type': 'text', 'text': text},
          ],
        },
      ],
      'usage': {'total_input_tokens': 7, 'total_output_tokens': 3},
    },
    truncated: (text) => {
      'status': 'incomplete',
      'steps': [
        {
          'type': 'model_output',
          'content': [
            {'type': 'text', 'text': text},
          ],
        },
      ],
    },
    blockedByStatus: {
      'status': 'failed',
      'errors': [
        {'code': 'safety'},
      ],
    },
    blockedError: {
      'error': {'code': 'safety'},
    },
  ),
  _Provider(
    name: 'OpenAI',
    make: (client, {attempt}) => OpenAiChatClient(
      _secretKey,
      model: 'm',
      httpClient: client,
      retryDelay: Duration.zero,
      attemptTimeout: attempt ?? const Duration(seconds: 30),
    ),
    completed: (text) => {
      'status': 'completed',
      'output': [
        {
          'type': 'message',
          'role': 'assistant',
          'content': [
            {'type': 'output_text', 'text': text},
          ],
        },
      ],
      'usage': {'input_tokens': 7, 'output_tokens': 3},
    },
    truncated: (text) => {
      'status': 'incomplete',
      'output': [
        {
          'type': 'message',
          'role': 'assistant',
          'content': [
            {'type': 'output_text', 'text': text},
          ],
        },
      ],
    },
    blockedByStatus: {
      'status': 'failed',
      'error': {'code': 'content_filter'},
    },
    blockedError: {
      'error': {'code': 'content_filter'},
    },
  ),
];

void main() {
  for (final provider in _providers) {
    group('${provider.name} client', () {
      late List<http.Request> requests;

      AiChatClient clientReturning(
        List<FutureOr<http.Response> Function()> responses, {
        Duration? attempt,
      }) {
        requests = [];
        return provider.make(
          MockClient((request) async {
            requests.add(request);
            return responses[requests.length - 1]();
          }),
          attempt: attempt,
        );
      }

      Future<AiChatResult> ask(AiChatClient client) => client.complete(
        system: 'dặn dò',
        timeout: const Duration(seconds: 30),
        messages: [
          AssistantChatMessage(role: AssistantRole.user, text: 'hỏi'),
        ],
      );

      Matcher unavailable(String reason, {int? status}) => throwsA(
        isA<AiUnavailableError>()
            .having((e) => e.reason, 'reason', reason)
            .having((e) => e.statusCode, 'statusCode', status),
      );

      test('answers and counts tokens', () async {
        final result = await ask(
          clientReturning([() => _json(provider.completed('Xin chào'))]),
        );
        expect(result.text, 'Xin chào');
        expect(result.stopReason, AiStopReason.completed);
        expect(result.inputTokens, 7);
        expect(result.outputTokens, 3);
      });

      test('a cut answer is reported as truncated', () async {
        final result = await ask(
          clientReturning([() => _json(provider.truncated('{"te'))]),
        );
        expect(result.stopReason, AiStopReason.truncated);
      });

      test('a safety block in the answer is reported as blocked', () async {
        final result = await ask(
          clientReturning([() => _json(provider.blockedByStatus)]),
        );
        expect(result.stopReason, AiStopReason.blocked);
      });

      test('HTTP 400 with a blocked code is reported as blocked', () async {
        final result = await ask(
          clientReturning([() => _json(provider.blockedError, 400)]),
        );
        expect(result.stopReason, AiStopReason.blocked);
        expect(requests, hasLength(1));
      });

      test('HTTP 400 with another code is an error without retry', () async {
        await expectLater(
          ask(
            clientReturning([
              () => _json({
                'error': {'code': 'invalid_argument'},
              }, 400),
            ]),
          ),
          unavailable('http', status: 400),
        );
        expect(requests, hasLength(1));
      });

      test('429 then success retries once', () async {
        final result = await ask(
          clientReturning([
            () => _json({'error': 'busy'}, 429),
            () => _json(provider.completed('Ổn')),
          ]),
        );
        expect(result.text, 'Ổn');
        expect(requests, hasLength(2));
      });

      test('5xx twice gives http error after exactly two calls', () async {
        await expectLater(
          ask(
            clientReturning([
              () => _json({}, 503),
              () => _json({}, 500),
            ]),
          ),
          unavailable('http', status: 500),
        );
        expect(requests, hasLength(2));
      });

      test('a network failure is retried then reported as network', () async {
        await expectLater(
          ask(
            clientReturning([
              () => throw http.ClientException('boom $_secretKey'),
              () => throw http.ClientException('boom'),
            ]),
          ),
          unavailable('network'),
        );
        expect(requests, hasLength(2));
      });

      test('a timeout is retried then reported as timeout', () async {
        await expectLater(
          ask(
            clientReturning([
              () => Completer<http.Response>().future,
              () => Completer<http.Response>().future,
            ], attempt: const Duration(milliseconds: 20)),
          ),
          unavailable('timeout'),
        );
        expect(requests, hasLength(2));
      });

      test('401 is not retried', () async {
        await expectLater(
          ask(clientReturning([() => _json({}, 401)])),
          unavailable('http', status: 401),
        );
        expect(requests, hasLength(1));
      });

      test('a body that is not a JSON object is a bad response', () async {
        await expectLater(
          ask(clientReturning([() => http.Response('<html>', 200)])),
          unavailable('bad_response', status: 200),
        );
        await expectLater(
          ask(clientReturning([() => http.Response('[1]', 200)])),
          unavailable('bad_response', status: 200),
        );
        expect(requests, hasLength(1));
      });

      test('an empty answer is reported without retry', () async {
        await expectLater(
          ask(clientReturning([() => _json(provider.completed('  '))])),
          unavailable('empty_response', status: 200),
        );
        expect(requests, hasLength(1));
      });

      test('errors never carry the key or the provider message', () async {
        Object? caught;
        try {
          await ask(
            clientReturning([
              () => throw http.ClientException('boom $_secretKey'),
              () => throw http.ClientException('boom $_secretKey'),
            ]),
          );
        } catch (e) {
          caught = e;
        }
        expect(caught, isA<AiUnavailableError>());
        expect('$caught', isNot(contains(_secretKey)));
        expect('$caught', isNot(contains('boom')));
      });
    });
  }
}
