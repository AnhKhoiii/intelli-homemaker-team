import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/assistant_call_guard.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';

// covers: AC-2, AC-3
void main() {
  group('guardAssistantCall', () {
    test('returns the value when the call succeeds', () async {
      final result = await guardAssistantCall(() async => 42);
      expect(result, 42);
    });

    test('rethrows an existing AssistantFailure without wrapping', () async {
      const failure = AssistantFailure(
        AssistantFailureKind.notMember,
        AssistantFailure.notMemberMessage,
      );

      await expectLater(
        guardAssistantCall<void>(() async => throw failure),
        throwsA(same(failure)),
      );
    });

    test('maps every AssistantErrorCode to its AssistantFailureKind', () async {
      final cases =
          <(protocol.AssistantErrorCode, AssistantFailureKind, String?)>[
            (
              protocol.AssistantErrorCode.consentRequired,
              AssistantFailureKind.consentRequired,
              'Cần đồng ý',
            ),
            (
              protocol.AssistantErrorCode.notMember,
              AssistantFailureKind.notMember,
              AssistantFailure.notMemberMessage,
            ),
            (
              protocol.AssistantErrorCode.invalidInput,
              AssistantFailureKind.invalidInput,
              'Dữ liệu sai',
            ),
            (
              protocol.AssistantErrorCode.quotaExceeded,
              AssistantFailureKind.quotaExceeded,
              'Hết lượt',
            ),
            (
              protocol.AssistantErrorCode.conversationNotFound,
              AssistantFailureKind.conversationNotFound,
              'Không thấy cuộc trò chuyện',
            ),
            (
              protocol.AssistantErrorCode.aiUnavailable,
              AssistantFailureKind.unavailable,
              null,
            ),
          ];

      for (final (code, expectedKind, expectedMessage) in cases) {
        await expectLater(
          guardAssistantCall<void>(
            () async => throw protocol.AssistantException(
              code: code,
              message: expectedMessage ?? 'ignored',
            ),
          ),
          throwsA(
            isA<AssistantFailure>()
                .having((f) => f.kind, 'kind', expectedKind)
                .having(
                  (f) => f.message,
                  'message',
                  expectedMessage ?? AssistantFailure.unavailableMessage,
                ),
          ),
        );
      }
    });

    test(
      'maps unexpected exceptions to unavailable without leaking details',
      () async {
        await expectLater(
          guardAssistantCall<void>(
            () async => throw StateError('secret db info'),
          ),
          throwsA(
            isA<AssistantFailure>()
                .having((f) => f.kind, 'kind', AssistantFailureKind.unavailable)
                .having(
                  (f) => f.message,
                  'message',
                  AssistantFailure.unavailableMessage,
                ),
          ),
        );
      },
    );
  });

  group('parseConversationId', () {
    test('parses a valid UUID string', () {
      const raw = '018e0000-0000-7000-8000-000000000001';
      final parsed = parseConversationId(raw);
      expect(parsed.uuid, raw);
    });

    test('throws conversationNotFound for malformed or empty IDs', () {
      for (final invalid in ['', 'not-a-uuid', '018e0000-0000-7000-8000']) {
        expect(
          () => parseConversationId(invalid),
          throwsA(
            isA<AssistantFailure>()
                .having(
                  (f) => f.kind,
                  'kind',
                  AssistantFailureKind.conversationNotFound,
                )
                .having(
                  (f) => f.message,
                  'message',
                  AssistantFailure.conversationNotFoundMessage,
                ),
          ),
        );
      }
    });
  });

  group('requireActiveFamily', () {
    test('returns the provided family UuidValue when present', () {
      final id = protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-00000000fa01',
      );
      expect(requireActiveFamily(() => id), id);
    });

    test('throws notMember when the provider returns null', () {
      expect(
        () => requireActiveFamily(() => null),
        throwsA(
          isA<AssistantFailure>()
              .having((f) => f.kind, 'kind', AssistantFailureKind.notMember)
              .having(
                (f) => f.message,
                'message',
                AssistantFailure.notMemberMessage,
              ),
        ),
      );
    });
  });
}
