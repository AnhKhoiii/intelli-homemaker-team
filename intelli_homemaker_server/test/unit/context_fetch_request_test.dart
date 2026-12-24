import 'package:intelli_homemaker_server/src/services/assistant/context/context_fetch_request.dart';
import 'package:test/test.dart';

void main() {
  // 2026-12-15 17:00Z == 2026-12-16 00:00 Vietnam time (UTC+7).
  final vnMidnightNow = DateTime.utc(2026, 12, 15, 17);

  group('parseFetchRequests', () {
    test('AC-1 returns empty list when input is not a list', () {
      expect(parseFetchRequests(null, now: vnMidnightNow), isEmpty);
      expect(parseFetchRequests({}, now: vnMidnightNow), isEmpty);
    });

    test('AC-1 ignores unknown kinds and caps at maxFetchRequests (2)', () {
      final result = parseFetchRequests(
        [
          'bad',
          {'kind': 'unknown'},
          {'kind': 'fullFridge'},
          {'kind': 'allTasks', 'includeCompleted': true},
          {'kind': 'monthlyStats', 'year': 2026, 'month': 12},
        ],
        now: vnMidnightNow,
      );

      expect(result.length, 2);
      expect(result[0].kind, ContextFetchKind.fullFridge);
      expect(result[1].kind, ContextFetchKind.allTasks);
      expect(result[1].includeCompleted, isTrue);
    });

    test(
      'AC-1 mealPlanRange defaults toDate to fromDate and clamps at 60 days',
      () {
        final result = parseFetchRequests(
          [
            {'kind': 'mealPlanRange', 'fromDate': '2026-12-16'},
            {
              'kind': 'mealPlanRange',
              'fromDate': '2026-12-01',
              'toDate': '2027-03-01',
            },
          ],
          now: vnMidnightNow,
        );

        expect(result.length, 2);
        expect(result[0].fromDate, '2026-12-16');
        expect(result[0].toDate, '2026-12-16');
        expect(result[1].fromDate, '2026-12-01');
        expect(result[1].toDate, '2027-01-30');
      },
    );

    test(
      'AC-1 mealPlanRange drops missing, invalid, or reversed date ranges',
      () {
        final result = parseFetchRequests(
          [
            {'kind': 'mealPlanRange'},
            {'kind': 'mealPlanRange', 'fromDate': '2026-02-30'},
            {
              'kind': 'mealPlanRange',
              'fromDate': '2026-12-16',
              'toDate': '2026-12-15',
            },
            {
              'kind': 'mealPlanRange',
              'fromDate': '2026-12-16',
              'toDate': 'not-a-date',
            },
          ],
          now: vnMidnightNow,
        );

        expect(result, isEmpty);
      },
    );

    test('AC-1 allTasks defaults includeCompleted to false', () {
      final result = parseFetchRequests(
        [
          {'kind': 'allTasks'},
          {'kind': 'allTasks', 'includeCompleted': 'yes'},
        ],
        now: vnMidnightNow,
      );

      expect(result.length, 2);
      expect(result[0].includeCompleted, isFalse);
      expect(result[1].includeCompleted, isFalse);
    });

    test(
      'AC-1 monthlyStats validates month, future month, and 24 month window in Vietnam time',
      () {
        final result = parseFetchRequests(
          [
            {'kind': 'monthlyStats', 'year': 2026, 'month': 0},
            {'kind': 'monthlyStats', 'year': 2026, 'month': 13},
            // Future relative to 2026-12 (VN time)
            {'kind': 'monthlyStats', 'year': 2027, 'month': 1},
            // 25 months back from 2026-12 -> 2024-11
            {'kind': 'monthlyStats', 'year': 2024, 'month': 11},
            // Exactly 24 months back -> 2024-12 (allowed)
            {'kind': 'monthlyStats', 'year': 2024, 'month': 12},
            // Current month -> 2026-12 (allowed)
            {'kind': 'monthlyStats', 'year': 2026, 'month': 12},
          ],
          now: vnMidnightNow,
        );

        expect(result.length, 2);
        expect(result[0].year, 2024);
        expect(result[0].month, 12);
        expect(result[1].year, 2026);
        expect(result[1].month, 12);
      },
    );
  });

  group('sanitizeFetchRequests', () {
    test('AC-1 sanitizes typed requests and enforces maxFetchRequests', () {
      final result = sanitizeFetchRequests(
        const [
          ContextFetchRequest(kind: ContextFetchKind.monthlyStats),
          ContextFetchRequest(kind: ContextFetchKind.fullFridge),
          ContextFetchRequest(kind: ContextFetchKind.allTasks),
          ContextFetchRequest(
            kind: ContextFetchKind.mealPlanRange,
            fromDate: '2026-12-16',
          ),
        ],
        now: vnMidnightNow,
      );

      expect(result.length, 2);
      expect(result[0].kind, ContextFetchKind.fullFridge);
      expect(result[1].kind, ContextFetchKind.allTasks);
      expect(result[1].includeCompleted, isFalse);
    });
  });
}
