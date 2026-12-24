import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/unit_conversion_helper.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;

/// Luật trừ tủ, dùng chung cho bản xem trước và lúc ghi.
class FridgeDeduction {
  /// Số nhỏ hơn mức này coi như 0.
  static const double epsilon = 1e-9;

  /// Hạn sớm trước, dòng không hạn ở cuối, cùng hạn thì theo id.
  static int compareRows(FridgeItem a, FridgeItem b) {
    final first = a.expiry;
    final second = b.expiry;
    var order = 0;
    if (first == null || second == null) {
      if (first != null) order = -1;
      if (second != null) order = 1;
    } else {
      order = first.compareTo(second);
    }
    return order != 0 ? order : a.id!.uuid.compareTo(b.id!.uuid);
  }

  /// Chia [quantity] (theo [unit]) cho [rows], theo đúng thứ tự đã cho; mỗi
  /// dòng chỉ bị trừ tối đa số đang có trong [remaining].
  ///
  /// Dòng không quy đổi được thì bỏ qua. [remaining] được cập nhật luôn, để
  /// nhiều dòng trừ cùng một dòng tủ nối tiếp nhau. Mỗi phần tử trả về là số
  /// đã trừ theo đơn vị của dòng tủ.
  static List<({UuidValue rowId, double amount})> allocate({
    required double quantity,
    required MeasuringUnit unit,
    required List<FridgeItem> rows,
    required Map<UuidValue, double> remaining,
    required Map<UuidValue, MeasuringUnit> unitMap,
  }) {
    final takes = <({UuidValue rowId, double amount})>[];
    var needed = quantity;
    for (final row in rows) {
      if (needed <= epsilon) break;
      final rowUnit = unitMap[row.measuringUnitId];
      final available = remaining[row.id] ?? 0;
      if (rowUnit == null || available <= epsilon) continue;
      final wanted = UnitConversionHelper.convert(
        needed,
        unit,
        rowUnit,
        unitMap,
      );
      if (wanted == null || wanted <= epsilon) continue;

      if (available >= wanted - epsilon) {
        needed = 0;
      } else {
        needed -= needed * available / wanted;
      }
      final amount = available < wanted ? available : wanted;
      remaining[row.id!] = available - amount;
      takes.add((rowId: row.id!, amount: amount));
    }
    return takes;
  }
}
