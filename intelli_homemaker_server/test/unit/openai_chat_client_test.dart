import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_client_factory.dart';
import 'package:intelli_homemaker_server/src/services/assistant/gemini_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/openai_chat_client.dart';
import 'package:test/test.dart';
import 'support/assistant_parse.dart';

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object> answer(String text, {String status = 'completed'}) => {
  'status': status,
  'output': [
    {
      'type': 'message',
      'role': 'assistant',
      'content': [
        {'type': 'output_text', 'text': text},
      ],
    },
  ],
  'usage': {'input_tokens': 11, 'output_tokens': 5},
};

void main() {
  late List<http.Request> requests;

  OpenAiChatClient clientReturning(List<http.Response> responses) {
    requests = [];
    return OpenAiChatClient(
      'sk-khoa-bi-mat',
      model: 'gpt-6-luna',
      retryDelay: Duration.zero,
      httpClient: MockClient((request) async {
        requests.add(request);
        return responses[requests.length - 1];
      }),
    );
  }

  Future<AiChatResult> ask(OpenAiChatClient client) => client.complete(
    system: 'dặn dò',
    timeout: const Duration(seconds: 30),
    messages: [
      AssistantChatMessage(role: AssistantRole.user, text: 'a'),
      AssistantChatMessage(role: AssistantRole.assistant, text: 'b'),
      AssistantChatMessage(role: AssistantRole.user, text: 'c'),
    ],
  );

  test('sends expected Responses API request and parses answer', () async {
    final result = await ask(
      clientReturning([jsonResponse(answer('Xin chào'))]),
    );

    expect(result.text, 'Xin chào');
    expect(result.stopReason, AiStopReason.completed);
    expect(result.inputTokens, 11);
    expect(result.outputTokens, 5);

    final request = requests.single;
    expect(request.url, OpenAiChatClient.defaultEndpoint);
    expect(request.headers['authorization'], 'Bearer sk-khoa-bi-mat');
    expect(request.url.toString(), isNot(contains('sk-khoa-bi-mat')));

    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(body['model'], 'gpt-6-luna');
    expect(body['store'], false);
    expect(body['instructions'], 'dặn dò');
    expect(body['max_output_tokens'], OpenAiChatClient.maxOutputTokens);
    expect(body['reasoning'], {'effort': 'low'});
    expect(body['input'], [
      {'role': 'user', 'content': 'a'},
      {'role': 'assistant', 'content': 'b'},
      {'role': 'user', 'content': 'c'},
    ]);
    expect(body, isNot(contains('text')));
  });

  test('normalizes AssistantService responseSchema for strict mode', () async {
    await clientReturning([jsonResponse(answer('{}'))]).complete(
      system: 'dặn dò',
      timeout: const Duration(seconds: 30),
      messages: [AssistantChatMessage(role: AssistantRole.user, text: 'a')],
      responseSchema: responseSchema.withFetch,
    );

    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    final format = (body['text'] as Map)['format'] as Map<String, dynamic>;
    expect(format['type'], 'json_schema');
    expect(format['name'], 'assistant_reply');
    expect(format['strict'], true);

    final schema = format['schema'] as Map<String, dynamic>;
    expect(schema['additionalProperties'], false);

    // Đảm bảo không còn maxItems và mọi object đều có additionalProperties: false.
    void verifyStrict(Object? node) {
      if (node is Map) {
        expect(node.containsKey('maxItems'), isFalse);
        if (node['type'] == 'object') {
          expect(node['additionalProperties'], false);
        }
        if (node['type'] is List) {
          expect((node['type'] as List).contains('object'), isFalse);
        }
        for (final value in node.values) {
          verifyStrict(value);
        }
      } else if (node is List) {
        for (final item in node) {
          verifyStrict(item);
        }
      }
    }

    verifyStrict(schema);

    // recipeDraft được chuyển sang anyOf với nhánh object strict và null.
    final actions = (schema['properties'] as Map)['actions'] as Map;
    final actionProps = (actions['items'] as Map)['properties'] as Map;
    final recipeDraft = actionProps['recipeDraft'] as Map;
    expect(recipeDraft['anyOf'], hasLength(2));
    final objectBranch = (recipeDraft['anyOf'] as List).first as Map;
    expect(objectBranch['type'], 'object');
    expect(objectBranch['additionalProperties'], false);
  });

  test('resolveEndpoint appends /responses when given a base URL', () {
    expect(
      OpenAiChatClient.resolveEndpoint('https://api.openai.com/v1').toString(),
      'https://api.openai.com/v1/responses',
    );
    expect(
      OpenAiChatClient.resolveEndpoint('https://proxy.local/v1/').toString(),
      'https://proxy.local/v1/responses',
    );
    expect(
      OpenAiChatClient.resolveEndpoint(
        'https://proxy.local/v1/responses',
      ).toString(),
      'https://proxy.local/v1/responses',
    );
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
    final client = OpenAiChatClient(
      'k',
      model: 'gpt-6-luna',
      retryDelay: Duration.zero,
      httpClient: MockClient((_) async {
        if (++calls == 1) throw http.ClientException('mất mạng');
        return jsonResponse(answer('ổn'));
      }),
    );

    expect((await ask(client)).text, 'ổn');
  });

  test('does not retry 401 or ordinary 400', () async {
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

  test('reports refusal or content_filter as blocked', () async {
    final refusal = await ask(
      clientReturning([
        jsonResponse({
          'status': 'completed',
          'output': [
            {
              'type': 'message',
              'role': 'assistant',
              'content': [
                {'type': 'refusal', 'refusal': 'Không thể trả lời'},
              ],
            },
          ],
        }),
      ]),
    );
    expect(refusal.stopReason, AiStopReason.blocked);

    final filtered = await ask(
      clientReturning([
        jsonResponse({
          'error': {'code': 'content_filter'},
        }, 400),
      ]),
    );
    expect(filtered.stopReason, AiStopReason.blocked);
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
      jsonResponse({'status': 'completed', 'output': []}),
    ]);

    await expectLater(ask(client), throwsA(isA<AiUnavailableError>()));
    expect(requests, hasLength(1));
  });

  group('AiClientFactory.fromPasswords', () {
    test('defaults to GeminiChatClient', () {
      final client = AiClientFactory.fromPasswords({
        'geminiApiKey': 'g-key',
      });
      expect(client, isA<GeminiChatClient>());
      expect((client as GeminiChatClient).model, AiClientFactory.geminiModelId);
    });

    test(
      'selects OpenAiChatClient with gpt-6-luna when aiProvider is codex',
      () {
        final client = AiClientFactory.fromPasswords({
          'aiProvider': 'codex',
          'codexApiKey': 'sk-test',
        });
        expect(client, isA<OpenAiChatClient>());
        final openai = client as OpenAiChatClient;
        expect(openai.model, 'gpt-6-luna');
        expect(openai.endpoint, OpenAiChatClient.defaultEndpoint);
      },
    );

    test('supports custom model, baseUrl and openaiApiKey fallback', () {
      final client = AiClientFactory.fromPasswords({
        'aiProvider': 'openai',
        'openaiApiKey': 'sk-test',
        'codexModel': 'gpt-6-luna',
        'codexBaseUrl': 'https://proxy.example.com/v1',
        'codexReasoningEffort': 'minimal',
      });
      expect(client, isA<OpenAiChatClient>());
      final openai = client as OpenAiChatClient;
      expect(openai.model, 'gpt-6-luna');
      expect(
        openai.endpoint.toString(),
        'https://proxy.example.com/v1/responses',
      );
      expect(openai.reasoningEffort, 'minimal');
    });

    test('returns null when codex key is missing', () {
      final client = AiClientFactory.fromPasswords({
        'aiProvider': 'codex',
        'geminiApiKey': 'g-key',
      });
      expect(client, isNull);
    });
  });
}
