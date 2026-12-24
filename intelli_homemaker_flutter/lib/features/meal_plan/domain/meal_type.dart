enum MealType {
  breakfast('Bữa sáng'),
  lunch('Bữa trưa'),
  dinner('Bữa tối'),
  snack('Bữa phụ');

  const MealType(this.label);

  final String label;

  String get title => label;

  /// Đọc bữa từ `MealPlanEntry.description` hoặc `MealRecipe.mealType`
  /// (`breakfast`, `dinner`, `snack`, chữ "sáng", "tối", "phụ"...). Không rõ thì là bữa trưa.
  static MealType fromDescription(String? description) {
    if (description == null) return MealType.lunch;
    final lower = description.trim().toLowerCase();
    if (lower.contains('breakfast') || lower.contains('sáng')) {
      return MealType.breakfast;
    }
    if (lower.contains('dinner') || lower.contains('tối')) {
      return MealType.dinner;
    }
    if (lower.contains('snack') || lower.contains('phụ')) {
      return MealType.snack;
    }
    return MealType.lunch;
  }
}
