/// Quan hệ của một đơn vị đo với đơn vị gốc.
class FridgeUnit {
  const FridgeUnit({
    required this.baseUnitId,
    this.scaleFactor,
    this.name = '',
  });

  final String name;

  final String baseUnitId;
  final double? scaleFactor;
}

/// Quy đổi đơn vị để hiện trên thẻ, cùng công thức với
/// `UnitConversionHelper` ở server. Server vẫn là bên quyết định khi ghi.
class FridgeUnits {
  const FridgeUnits(this.byId);

  final Map<String, FridgeUnit> byId;

  /// `null` khi hai đơn vị không cùng gốc.
  double? convert(double quantity, String from, String to) {
    if (from == to) return quantity;
    final source = _root(from);
    final target = _root(to);
    if (source.rootId != target.rootId || target.factor == 0) return null;
    return quantity * source.factor / target.factor;
  }

  ({String rootId, double factor}) _root(String id) {
    var current = id;
    var factor = 1.0;
    final visited = <String>{};
    while (visited.add(current)) {
      final unit = byId[current];
      if (unit == null ||
          unit.baseUnitId == current ||
          !byId.containsKey(unit.baseUnitId)) {
        break;
      }
      factor *= unit.scaleFactor ?? 1.0;
      current = unit.baseUnitId;
    }
    return (rootId: current, factor: factor);
  }
}
