import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/meal_type_label.dart';

// covers: AC-10
void main() {
  group('mealTypeLabelOrNull', () {
    test(
      'normalizes English and Vietnamese meal labels regardless of case',
      () {
        expect(mealTypeLabelOrNull('breakfast'), 'Bữa sáng');
        expect(mealTypeLabelOrNull('  Bữa Sáng '), 'Bữa sáng');
        expect(mealTypeLabelOrNull('LUNCH'), 'Bữa trưa');
        expect(mealTypeLabelOrNull('bữa trưa'), 'Bữa trưa');
        expect(mealTypeLabelOrNull('Dinner'), 'Bữa tối');
        expect(mealTypeLabelOrNull('BỮA TỐI'), 'Bữa tối');
        expect(mealTypeLabelOrNull('snack'), 'Ăn vặt');
        expect(mealTypeLabelOrNull('Ăn vặt'), 'Ăn vặt');
      },
    );

    test('returns null for null or whitespace-only input', () {
      expect(mealTypeLabelOrNull(null), isNull);
      expect(mealTypeLabelOrNull(''), isNull);
      expect(mealTypeLabelOrNull('   '), isNull);
    });

    test('preserves trimmed unknown labels', () {
      expect(mealTypeLabelOrNull('  Bữa khuya  '), 'Bữa khuya');
    });
  });

  group('normalizeMealTypeLabel', () {
    test('defaults empty or null labels to Bữa tối', () {
      expect(normalizeMealTypeLabel(null), 'Bữa tối');
      expect(normalizeMealTypeLabel(''), 'Bữa tối');
      expect(normalizeMealTypeLabel('   '), 'Bữa tối');
    });

    test('delegates known labels to mealTypeLabelOrNull', () {
      expect(normalizeMealTypeLabel('breakfast'), 'Bữa sáng');
      expect(normalizeMealTypeLabel('snack'), 'Ăn vặt');
      expect(normalizeMealTypeLabel('Bữa xế'), 'Bữa xế');
    });
  });
}
