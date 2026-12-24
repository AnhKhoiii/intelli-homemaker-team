import 'package:flutter/foundation.dart';

@immutable
class FridgeItem {
  const FridgeItem({
    required this.id,
    required this.foodId,
    required this.name,
    required this.iconKey,
    this.unitName,
    this.quantity,
    this.expiryDate,
    required this.note,
  });

  final String id;
  final String foodId;
  final String name;
  final String iconKey;
  final String? unitName;
  final double? quantity;
  final DateTime? expiryDate;
  final String note;

  FridgeItem copyWith({
    String? id,
    String? foodId,
    String? name,
    String? iconKey,
    String? unitName,
    double? quantity,
    DateTime? expiryDate,
    String? note,
  }) {
    return FridgeItem(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      unitName: unitName ?? this.unitName,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      note: note ?? this.note,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FridgeItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
