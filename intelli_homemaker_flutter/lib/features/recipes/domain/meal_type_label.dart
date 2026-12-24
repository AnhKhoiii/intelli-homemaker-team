/// Đưa nhãn loại bữa (tiếng Anh hoặc tiếng Việt) về nhãn hiển thị tiếng Việt.
/// Trả `null` khi [raw] trống, giữ nguyên nhãn lạ.
String? mealTypeLabelOrNull(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'breakfast':
    case 'bữa sáng':
      return 'Bữa sáng';
    case 'lunch':
    case 'bữa trưa':
      return 'Bữa trưa';
    case 'dinner':
    case 'bữa tối':
      return 'Bữa tối';
    case 'snack':
    case 'ăn vặt':
      return 'Ăn vặt';
    default:
      final trimmed = raw?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

/// Như [mealTypeLabelOrNull] nhưng nhãn trống thành "Bữa tối".
String normalizeMealTypeLabel(String? raw) =>
    mealTypeLabelOrNull(raw) ?? 'Bữa tối';
