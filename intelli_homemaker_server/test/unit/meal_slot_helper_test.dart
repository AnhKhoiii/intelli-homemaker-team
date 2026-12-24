import 'package:intelli_homemaker_server/src/helpers/meal_slot_helper.dart';
import 'package:test/test.dart';

/// Cùng bộ dữ liệu với `meal_slot_parity_test.dart` ở app Flutter. Sửa một
/// bên thì sửa cả hai.
const mealSlotCases = <String?, String>{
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
  test('MealSlotHelper.slotOf đọc đúng từng tên bữa', () {
    mealSlotCases.forEach((input, expected) {
      expect(MealSlotHelper.slotOf(input), expected, reason: '$input');
    });
  });

  test('sameSlot so theo bữa, không theo chữ', () {
    expect(MealSlotHelper.sameSlot('Bữa tối', 'dinner'), isTrue);
    expect(MealSlotHelper.sameSlot('snack', 'lunch'), isFalse);
  });
}
