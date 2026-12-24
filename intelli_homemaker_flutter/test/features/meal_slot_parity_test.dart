import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';

/// Cùng bộ dữ liệu với `meal_slot_helper_test.dart` ở máy chủ. Sửa một bên
/// thì sửa cả hai.
const _mealSlotCases = <String?, String>{
  null: 'lunch',
  '': 'lunch',
  'breakfast': 'breakfast',
  'Bữa sáng': 'breakfast',
  ' DINNER ': 'dinner',
  'Bữa tối': 'dinner',
  'snack': 'snack',
  'Bữa phụ': 'snack',
  'lunch': 'lunch',
  'Bữa trưa': 'lunch',
  'linh tinh': 'lunch',
};

void main() {
  test('MealType.fromDescription khớp MealSlotHelper của máy chủ', () {
    _mealSlotCases.forEach((input, expected) {
      expect(
        MealType.fromDescription(input).name,
        expected,
        reason: '$input',
      );
    });
  });
}
