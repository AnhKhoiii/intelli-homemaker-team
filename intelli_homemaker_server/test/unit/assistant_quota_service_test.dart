import 'package:intelli_homemaker_server/src/services/assistant/assistant_quota_service.dart';
import 'package:test/test.dart';

void main() {
  group('AssistantQuotaService.parseLimit', () {
    test('AC-5 uses the default when the setting is absent', () {
      expect(AssistantQuotaService.parseLimit(null), 20);
    });

    test('AC-5 parses trimmed non-negative integer settings', () {
      expect(AssistantQuotaService.parseLimit(' 5 '), 5);
      expect(AssistantQuotaService.parseLimit('0'), 0);
    });

    test('AC-5 rejects blank, malformed, and negative settings', () {
      expect(AssistantQuotaService.parseLimit(''), isNull);
      expect(AssistantQuotaService.parseLimit('abc'), isNull);
      expect(AssistantQuotaService.parseLimit('1.5'), isNull);
      expect(AssistantQuotaService.parseLimit('-1'), isNull);
    });
  });

  group('AssistantQuotaService.dayKey', () {
    test('AC-1 follows the Vietnam calendar day on both sides of midnight', () {
      expect(
        AssistantQuotaService.dayKey(DateTime.utc(2026, 1, 4, 16, 59, 59)),
        '2026-01-04',
      );
      expect(
        AssistantQuotaService.dayKey(DateTime.utc(2026, 1, 4, 17)),
        '2026-01-05',
      );
    });
  });
}
