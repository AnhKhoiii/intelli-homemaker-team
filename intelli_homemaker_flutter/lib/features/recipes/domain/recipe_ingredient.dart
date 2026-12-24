import 'package:flutter/foundation.dart';

/// Nguyên liệu có cấu trúc gắn với thực phẩm danh mục, số lượng và đơn vị đo.
@immutable
class RecipeIngredient {
  const RecipeIngredient({
    this.foodItemId,
    required this.name,
    this.quantity = 1.0,
    this.measuringUnitId,
    this.unitName,
  });

  final String? foodItemId;
  final String name;
  final double quantity;
  final String? measuringUnitId;
  final String? unitName;

  /// Định dạng số lượng gọn (bỏ phần `.0` dư, tối đa 3 chữ số thập phân).
  static String formatQuantity(double value) {
    if ((value - value.roundToDouble()).abs() < 1e-9) {
      return value.round().toString();
    }
    return value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Đọc số lượng từ chuỗi người dùng nhập (hỗ trợ cả dấu phẩy `,` và dấu chấm `.`).
  static double? parseQuantity(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite || parsed <= 0) return null;
    return parsed;
  }

  /// Tách số lượng đứng đầu và tên từ một dòng chữ (vd: `2,5 Thịt bò`). Không
  /// có số lượng thì dùng 1.
  static ({double quantity, String name}) parseEntry(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(r'^(\d+(?:[.,]\d+)?)\s+(.+)$').firstMatch(trimmed);
    if (match != null) {
      final qty = double.tryParse(match.group(1)!.replaceAll(',', '.')) ?? 1.0;
      return (quantity: qty > 0 ? qty : 1.0, name: match.group(2)!.trim());
    }
    return (quantity: 1.0, name: trimmed);
  }

  /// Chuỗi hiển thị đầy đủ (vd: `2 quả Trứng gà` hoặc `1.5 kg Gạo arborio`).
  String get displayLabel {
    final qtyText = quantity > 0 ? '${formatQuantity(quantity)} ' : '';
    final cleanUnit = unitName?.trim() ?? '';
    final unitText = cleanUnit.isNotEmpty ? '$cleanUnit ' : '';
    return '$qtyText$unitText${name.trim()}'.trim();
  }

  RecipeIngredient copyWith({
    String? foodItemId,
    String? name,
    double? quantity,
    String? measuringUnitId,
    bool clearMeasuringUnit = false,
    String? unitName,
  }) {
    return RecipeIngredient(
      foodItemId: foodItemId ?? this.foodItemId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      measuringUnitId: clearMeasuringUnit
          ? null
          : (measuringUnitId ?? this.measuringUnitId),
      unitName: clearMeasuringUnit ? null : (unitName ?? this.unitName),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeIngredient &&
          runtimeType == other.runtimeType &&
          foodItemId == other.foodItemId &&
          name == other.name &&
          quantity == other.quantity &&
          measuringUnitId == other.measuringUnitId &&
          unitName == other.unitName;

  @override
  int get hashCode =>
      Object.hash(foodItemId, name, quantity, measuringUnitId, unitName);
}
