import 'package:intelli_homemaker_server/src/services/assistant/ask_deadline.dart';
import 'package:test/test.dart';

void main() {
  group('AskDeadline', () {
    test('AC-6 remaining starts at budget and decreases as clock advances', () {
      var now = DateTime.utc(2026, 12, 16, 10, 0, 0);
      final deadline = AskDeadline(
        budget: const Duration(seconds: 50),
        clock: () => now,
      );

      expect(deadline.remaining, const Duration(seconds: 50));

      now = now.add(const Duration(seconds: 18));
      expect(deadline.remaining, const Duration(seconds: 32));
    });

    test(
      'AC-6 remaining clamps to Duration.zero when elapsed exceeds budget',
      () {
        var now = DateTime.utc(2026, 12, 16, 10, 0, 0);
        final deadline = AskDeadline(
          budget: const Duration(seconds: 50),
          clock: () => now,
        );

        now = now.add(const Duration(seconds: 50));
        expect(deadline.remaining, Duration.zero);

        now = now.add(const Duration(seconds: 15));
        expect(deadline.remaining, Duration.zero);
      },
    );
  });
}
