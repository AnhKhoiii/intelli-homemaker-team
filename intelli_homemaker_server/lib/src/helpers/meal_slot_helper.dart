/// Nhận ra bữa ăn từ `MealPlanEntry.description`, đúng như
/// `MealType.fromDescription` ở app: chữ có "sáng", "tối", "phụ" (hoặc
/// `breakfast`, `dinner`, `snack`), còn lại là bữa trưa. Hai bên có test cùng
/// bộ dữ liệu.
abstract final class MealSlotHelper {
  static const Set<String> slots = {'breakfast', 'lunch', 'dinner', 'snack'};

  /// Một trong `breakfast`, `lunch`, `dinner`, `snack`.
  static String slotOf(String? description) {
    final lower = (description ?? '').trim().toLowerCase();
    if (lower.contains('breakfast') || lower.contains('sáng')) {
      return 'breakfast';
    }
    if (lower.contains('dinner') || lower.contains('tối')) return 'dinner';
    if (lower.contains('snack') || lower.contains('phụ')) return 'snack';
    return 'lunch';
  }

  static bool sameSlot(String? a, String? b) => slotOf(a) == slotOf(b);
}
