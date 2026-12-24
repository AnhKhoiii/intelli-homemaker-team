import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:test/test.dart';

import 'support/assistant_parse.dart';

void main() {
  test('text rỗng nhưng có đề xuất thì dùng câu dẫn mặc định', () {
    final reply = parseReply(
      '{"text":"  ","suggestions":[{"name":"Canh rau","reason":"dễ nấu"}],'
      '"actions":[]}',
      candidates: const [],
      expiringSoon: const [],
    );
    expect(reply.text, AssistantReplyParser.emptyTextFallback);
    expect(reply.suggestions, hasLength(1));
  });

  test('text rỗng, không gợi ý, không đề xuất thì vẫn là bad_json', () {
    expect(
      () => parseReply(
        '{"text":"","suggestions":[],"actions":[]}',
        candidates: const [],
        expiringSoon: const [],
      ),
      throwsA(isA<AiUnavailableError>()),
    );
  });
}
