import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_client_factory.dart';
import 'package:test/test.dart';

AiRecipient? _recipient(Map<String, String> passwords) =>
    AiClientFactory.resolve(passwords)?.recipient;

void main() {
  group('AiClientFactory.resolve recipient (AC-1)', () {
    test('empty, gemini and unknown providers send to Gemini', () {
      for (final provider in [null, '', 'gemini', 'lạ']) {
        final recipient = _recipient({
          'aiProvider': ?provider,
        });
        expect(recipient?.id, 'gemini', reason: '$provider');
        expect(recipient?.kind, AiRecipientKind.gemini);
        expect(recipient?.host, isNull);
      }
    });

    test('openai without base URL, or api.openai.com, sends to OpenAI', () {
      expect(_recipient({'aiProvider': 'codex'})?.id, 'openai');
      expect(
        _recipient({
          'aiProvider': 'openai',
          'openaiBaseUrl': 'https://API.OpenAI.com/v1',
        })?.kind,
        AiRecipientKind.openai,
      );
    });

    test('another host is custom, with the port only when not default', () {
      final plain = _recipient({
        'aiProvider': 'codex',
        'codexBaseUrl': 'https://Proxy.Example.com/v1',
      });
      expect(plain?.id, 'custom:proxy.example.com');
      expect(plain?.host, 'proxy.example.com');
      expect(plain?.kind, AiRecipientKind.custom);

      expect(
        _recipient({
          'aiProvider': 'codex',
          'codexBaseUrl': 'https://proxy.example.com:443/v1',
        })?.id,
        'custom:proxy.example.com',
      );
      expect(
        _recipient({
          'aiProvider': 'codex',
          'codexBaseUrl': 'http://localhost:8080',
        })?.id,
        'custom:localhost:8080',
      );
    });

    test('user info in the URL never reaches the recipient', () {
      final recipient = _recipient({
        'aiProvider': 'codex',
        'codexBaseUrl': 'https://tên:mậtkhẩu@proxy.example.com/v1',
      });
      expect(recipient?.id, 'custom:proxy.example.com');
      expect('${recipient?.id}${recipient?.host}', isNot(contains('mậtkhẩu')));
    });

    test('codexBaseUrl wins over openaiBaseUrl', () {
      expect(
        _recipient({
          'aiProvider': 'codex',
          'codexBaseUrl': 'https://a.example.com',
          'openaiBaseUrl': 'https://b.example.com',
        })?.id,
        'custom:a.example.com',
      );
    });

    test('a bad base URL has no recipient and no client', () {
      for (final url in ['ftp://x.example.com', 'không phải url', 'https://']) {
        expect(
          AiClientFactory.resolve({
            'aiProvider': 'codex',
            'codexApiKey': 'k',
            'codexBaseUrl': url,
          }),
          isNull,
          reason: url,
        );
      }
    });

    test('a missing API key still has a recipient but no client', () {
      final gemini = AiClientFactory.resolve({});
      expect(gemini?.recipient.id, 'gemini');
      expect(gemini?.client, isNull);
      final openAi = AiClientFactory.resolve({'aiProvider': 'codex'});
      expect(openAi?.recipient.id, 'openai');
      expect(openAi?.client, isNull);
    });
  });
}
