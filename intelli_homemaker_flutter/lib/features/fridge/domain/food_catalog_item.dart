import 'package:flutter/foundation.dart';

@immutable
class FoodCatalogItem {
  const FoodCatalogItem({
    required this.id,
    required this.name,
    required this.categoryName,
    this.unitName,
    required this.tracksQuantity,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String categoryName;
  final String? unitName;
  final bool tracksQuantity;
  final String iconKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FoodCatalogItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
