import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;

/// Quy đổi giữa các đơn vị đo có chung đơn vị gốc (`baseUnit`, `scaleFactor`).
class UnitConversionHelper {
  /// `null` khi [from] và [to] không cùng gốc nên không quy đổi được.
  static double? convert(
    double quantity,
    MeasuringUnit from,
    MeasuringUnit to,
    Map<UuidValue, MeasuringUnit> unitMap,
  ) {
    if (from.id == to.id) return quantity;

    final fromRoot = _resolveRoot(from, unitMap);
    final toRoot = _resolveRoot(to, unitMap);
    if (fromRoot.rootId != toRoot.rootId || toRoot.factorToRoot == 0) {
      return null;
    }
    return quantity * fromRoot.factorToRoot / toRoot.factorToRoot;
  }

  static ({UuidValue? rootId, double factorToRoot}) _resolveRoot(
    MeasuringUnit unit,
    Map<UuidValue, MeasuringUnit> unitMap,
  ) {
    var current = unit;
    var factor = 1.0;
    final visited = <UuidValue>{};

    while (true) {
      final currentId = current.id;
      if (currentId != null && !visited.add(currentId)) break;

      final parentId = current.baseUnitId;
      if (currentId != null && parentId == currentId) break;

      final parent = unitMap[parentId];
      if (parent == null) break;

      factor *= current.scaleFactor ?? 1.0;
      current = parent;
    }
    return (rootId: current.id, factorToRoot: factor);
  }
}
