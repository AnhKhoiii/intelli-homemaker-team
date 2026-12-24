/// Một lần đổi số lượng của thực phẩm trong tháng (dương là thêm, âm là dùng).
class StatEntry {
  const StatEntry({
    required this.timestamp,
    required this.quantityChange,
    required this.unitName,
  });

  final DateTime timestamp;
  final double quantityChange;
  final String unitName;
}

/// Biến động của một thực phẩm trong một tháng.
class MonthlyFoodStat {
  const MonthlyFoodStat({
    required this.foodId,
    required this.foodName,
    required this.unitName,
    required this.openingQuantity,
    required this.totalAdded,
    required this.totalConsumed,
    required this.closingQuantity,
    required this.entries,
  });

  /// Mã thực phẩm trong danh mục, rỗng nếu server không gửi.
  final String foodId;
  final String foodName;
  final String unitName;
  final double openingQuantity;
  final double totalAdded;
  final double totalConsumed;
  final double closingQuantity;
  final List<StatEntry> entries;

  /// Khóa để mở rộng thẻ: mã thực phẩm, hoặc tên khi không có mã.
  String get key => foodId.isEmpty ? foodName : foodId;
}
