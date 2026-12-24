/// Một nguyên liệu còn thiếu đã khớp danh mục thực phẩm.
class MissingItemView {
  const MissingItemView({
    required this.foodItemId,
    required this.name,
    this.quantity = 0,
    this.unitId,
    this.unitName,
  });

  final String foodItemId;
  final String name;
  final double quantity;
  final String? unitId;
  final String? unitName;
}

/// Một thẻ món trợ lý gợi ý.
class MealSuggestionView {
  const MealSuggestionView({
    this.recipeId,
    required this.name,
    this.reason = '',
    this.useSoon = const [],
    this.have = const [],
    this.missing = const [],
    this.missingItems = const [],
  });

  /// `null` khi món chưa có công thức trong app.
  final String? recipeId;
  final String name;
  final String reason;
  final List<String> useSoon;
  final List<String> have;
  final List<String> missing;
  final List<MissingItemView> missingItems;
}
