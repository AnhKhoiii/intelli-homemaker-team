import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/gemini_chat_client.dart';
import 'package:test/test.dart';

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object> answer(String text, {String status = 'completed'}) => {
  'status': status,
  'steps': [
    {
      'type': 'model_output',
      'content': [
        {'type': 'text', 'text': text},
      ],
    },
  ],
  'usage': {'total_input_tokens': 7, 'total_output_tokens': 3},
};

void main() {
  late List<http.Request> requests;

  GeminiChatClient clientReturning(List<http.Response> responses) {
    requests = [];
    return GeminiChatClient(
      'khoa-bi-mat',
      model: 'gemini-3.5-flash-lite',
      retryDelay: Duration.zero,
      httpClient: MockClient((request) async {
        requests.add(request);
        return responses[requests.length - 1];
      }),
    );
  }

  Future<AiChatResult> ask(GeminiChatClient client) => client.complete(
    system: 'dặn dò',
    timeout: const Duration(seconds: 30),
    messages: [
      AssistantChatMessage(role: AssistantRole.user, text: 'a'),
      AssistantChatMessage(role: AssistantRole.assistant, text: 'b'),
      AssistantChatMessage(role: AssistantRole.user, text: 'c'),
    ],
  );

  test('adds the response schema only when one is given', () async {
    await ask(clientReturning([jsonResponse(answer('a'))]));
    expect(
      jsonDecode(requests.single.body) as Map,
      isNot(contains('response_format')),
    );

    await clientReturning([jsonResponse(answer('{}'))]).complete(
      system: 'dặn dò',
      timeout: const Duration(seconds: 30),
      messages: [AssistantChatMessage(role: AssistantRole.user, text: 'a')],
      responseSchema: {'type': 'object'},
    );
    expect((jsonDecode(requests.single.body) as Map)['response_format'], {
      'type': 'text',
      'mime_type': 'application/json',
      'schema': {'type': 'object'},
    });
  });

  test('sends the expected request and reads the answer', () async {
    final result = await ask(
      clientReturning([jsonResponse(answer('Xin chào'))]),
    );

    expect(result.text, 'Xin chào');
    expect(result.stopReason, AiStopReason.completed);
    expect(result.inputTokens, 7);
    expect(result.outputTokens, 3);
    final request = requests.single;
    expect(request.headers['x-goog-api-key'], 'khoa-bi-mat');
    expect(request.url.toString(), isNot(contains('khoa-bi-mat')));
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(body['model'], 'gemini-3.5-flash-lite');
    expect(body['store'], false);
    expect(body['system_instruction'], 'dặn dò');
    expect((body['input'] as List).map((s) => (s as Map)['type']), [
      'user_input',
      'model_output',
      'user_input',
    ]);
    expect(body['generation_config'], {
      'max_output_tokens': GeminiChatClient.maxOutputTokens,
      'thinking_level': 'minimal',
    });
  });

  test('retries once after 429', () async {
    final result = await ask(
      clientReturning([jsonResponse({}, 429), jsonResponse(answer('ổn'))]),
    );

    expect(result.text, 'ổn');
    expect(requests, hasLength(2));
  });

  test('gives up after two 503 responses', () async {
    final client = clientReturning([
      jsonResponse({}, 503),
      jsonResponse({}, 503),
    ]);

    await expectLater(ask(client), throwsA(isA<AiUnavailableError>()));
    expect(requests, hasLength(2));
  });

  test('retries once after a network error', () async {
    var calls = 0;
    final client = GeminiChatClient(
      'k',
      model: 'm',
      retryDelay: Duration.zero,
      httpClient: MockClient((_) async {
        if (++calls == 1) throw http.ClientException('mất mạng');
        return jsonResponse(answer('ổn'));
      }),
    );

    expect((await ask(client)).text, 'ổn');
  });

  test('does not retry 401 or an ordinary 400', () async {
    for (final status in [401, 400]) {
      final client = clientReturning([
        jsonResponse({
          'error': {'code': 'invalid_request'},
        }, status),
      ]);

      await expectLater(ask(client), throwsA(isA<AiUnavailableError>()));
      expect(requests, hasLength(1));
    }
  });

  test('reports a safety block', () async {
    final result = await ask(
      clientReturning([
        jsonResponse({
          'error': {'code': 'safety'},
        }, 400),
      ]),
    );

    expect(result.stopReason, AiStopReason.blocked);
  });

  test('reports a truncated answer', () async {
    final result = await ask(
      clientReturning([jsonResponse(answer('nửa', status: 'incomplete'))]),
    );

    expect(result.stopReason, AiStopReason.truncated);
    expect(result.text, 'nửa');
  });

  test('rejects a 200 response without text', () async {
    final client = clientReturning([
      jsonResponse({'status': 'completed', 'steps': []}),
    ]);

    await expectLater(ask(client), throwsA(isA<AiUnavailableError>()));
    expect(requests, hasLength(1));
  });
}
