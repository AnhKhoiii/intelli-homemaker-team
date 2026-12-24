import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:test/test.dart';

void main() {
  group('assistant_text', () {
    test(
      'AC-1 cut preserves short text and truncates by runes with ellipsis',
      () {
        expect(cut('abc', 3), 'abc');
        expect(cut('abcd', 3), 'ab…');
        // Vietnamese combining/precomposed runes stay intact without splitting.
        expect(cut('phở bò tái', 6), 'phở b…');
      },
    );

    test('AC-1 flattenText collapses whitespace and bullets then trims', () {
      expect(
        flattenText('  trứng •  sữa\n\t tươi  ', maxLength: 30),
        'trứng sữa tươi',
      );
      expect(
        flattenText('trứng   sữa   tươi', maxLength: 8),
        'trứng s…',
      );
    });

    test(
      'AC-4 cleanSingleLineText and cleanMultiWordText handle invalid or blank input',
      () {
        expect(cleanSingleLineText(123, 20), isNull);
        expect(cleanSingleLineText('  •  ', 20), isNull);
        expect(cleanSingleLineText('a • b', 20), 'a b');

        expect(cleanMultiWordText(null, 20), isNull);
        expect(cleanMultiWordText('   \n  ', 20), isNull);
        expect(cleanMultiWordText('a • b', 20), 'a • b');
      },
    );

    test(
      'AC-1 cleanTaskText strips [PERSONAL] and [DONE] case-insensitively',
      () {
        expect(
          cleanTaskText('[personal]  Mua [DONE] • sữa  ', maxLength: 40),
          'Mua sữa',
        );
        expect(
          cleanTaskText('[PERSONAL][done]', maxLength: 40),
          isNull,
        );
        expect(
          cleanTaskText('Mua • sữa', maxLength: 40, flattenBullets: false),
          'Mua • sữa',
        );
      },
    );

    test(
      'AC-4 cleanNames filters non-strings, flattens, and caps at maxIngredientNames',
      () {
        final raw = [
          '  thịt   bò ',
          42,
          '   ',
          for (var i = 0; i < AssistantLimits.maxIngredientNames + 5; i++)
            'món $i',
        ];
        final cleaned = cleanNames(raw);
        expect(cleaned.length, AssistantLimits.maxIngredientNames);
        expect(cleaned.first, 'thịt bò');
        expect(cleanNames('not a list'), isEmpty);
      },
    );

    test(
      'AC-1 mealSlotLabel maps known slots and returns null for unknown',
      () {
        expect(mealSlotLabel('Breakfast'), 'bữa sáng');
        expect(mealSlotLabel(' lunch '), 'bữa trưa');
        expect(mealSlotLabel('DINNER'), 'bữa tối');
        expect(mealSlotLabel('snack'), 'bữa phụ');
        expect(mealSlotLabel('brunch'), isNull);
        expect(mealSlotLabel(null), isNull);
        expect(mealSlotLabel(''), isNull);
      },
    );

    test(
      'AC-4 parseIsoDate validates real calendar dates and rejects invalid ones',
      () {
        expect(parseIsoDate('2026-12-15'), DateTime.utc(2026, 12, 15));
        expect(parseIsoDate(' 2024-02-29 '), DateTime.utc(2024, 2, 29));
        expect(parseIsoDate('2025-02-29'), isNull);
        expect(parseIsoDate('2026-13-01'), isNull);
        expect(parseIsoDate('15/12/2026'), isNull);
        expect(parseIsoDate(null), isNull);
      },
    );

    test(
      'AC-1 isoDay, formatDate, and formatQuantity format deterministically',
      () {
        final day = DateTime.utc(2026, 1, 5);
        expect(isoDay(day), '2026-01-05');
        expect(formatDate(day), '05/01/2026');
        expect(formatQuantity(2.0), '2');
        expect(formatQuantity(1.5), '1,5');
        expect(formatQuantity(1.25), '1,25');
      },
    );

    test(
      'AC-4 parseActionDate enforces [today, today + maxActionDaysAhead]',
      () {
        final today = DateTime.utc(2026, 12, 15);
        final maxDay = today.add(
          const Duration(days: AssistantLimits.maxActionDaysAhead),
        );
        final tooFar = today.add(
          const Duration(days: AssistantLimits.maxActionDaysAhead + 1),
        );
        final yesterday = today.subtract(const Duration(days: 1));

        expect(parseActionDate(isoDay(today), today), isoDay(today));
        expect(parseActionDate(isoDay(maxDay), today), isoDay(maxDay));
        expect(parseActionDate(isoDay(tooFar), today), isNull);
        expect(parseActionDate(isoDay(yesterday), today), isNull);
        expect(parseActionDate(123, today), isNull);
      },
    );

    test('AC-4 parseOptionalActionDate maps null or blank to empty string', () {
      final today = DateTime.utc(2026, 12, 15);
      expect(parseOptionalActionDate(null, today), '');
      expect(parseOptionalActionDate('   ', today), '');
      expect(parseOptionalActionDate('2026-12-16', today), '2026-12-16');
      expect(parseOptionalActionDate('2026-12-14', today), isNull);
    });

    test(
      'AC-1 isTaskCompleted and cleanTaskDescription handle tags and max length',
      () {
        expect(isTaskCompleted('[done] xong rồi'), isTrue);
        expect(isTaskCompleted('chưa xong'), isFalse);
        expect(isTaskCompleted(null), isFalse);

        expect(cleanTaskDescription(null), '');
        expect(cleanTaskDescription('  [PERSONAL]  '), '');
        final longDesc = List.filled(200, 'a').join();
        final cleaned = cleanTaskDescription('[DONE] $longDesc');
        expect(cleaned.runes.length, maxTaskDescriptionForPrompt);
        expect(cleaned.endsWith('…'), isTrue);
      },
    );
  });
}
