import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/stated_amount_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/unit_conversion_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_deduction.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;

/// Số giá trị của AI bị bỏ vì người dùng không nói, chỉ để ghi log.
class DroppedValues {
  int quantity = 0;
  int expiry = 0;
}

/// Đổi `fridgeChanges` của AI thành bản xem trước đã nối với danh mục.
///
/// Hàm thuần, không đụng cơ sở dữ liệu. AI chỉ đề xuất: món và đơn vị chỉ được
/// nhận khi tên khớp chính xác (bỏ dấu, chữ thường), số lượng và hạn chỉ được
/// giữ khi tin nhắn mới nhất có nói tới.
class FridgeProposalService {
  static const int maxLines = 20;

  /// `null` khi không còn dòng nào hợp lệ.
  ///
  /// [sent] là đúng danh sách đã đưa vào lời nhắc (mã `F1` là phần tử đầu),
  /// [stock] là mọi dòng tủ của gia đình. [cooked] là công thức người dùng nói
  /// đã nấu: nguyên liệu của nó thành dòng trừ, đứng sau các dòng AI ghi.
  /// Số và hạn của dòng AI được đối chiếu với [latestUserMessage] (AC-20,
  /// AC-21), dòng từ công thức thì không.
  FridgeChangeProposal? build(
    List<Object?> changes, {
    required UuidValue familyGroupId,
    required List<FridgeItem> sent,
    required List<FridgeItem> stock,
    required List<FoodItem> catalog,
    required List<MeasuringUnit> units,
    required DateTime now,
    required String latestUserMessage,
    MealRecipe? cooked,
    DroppedValues? dropped,
  }) {
    final today = MealSuggestionService.vietnamDate(now);
    final inFridge = {
      for (final item in sent)
        if (item.foodItem != null) item.foodItemId: item.foodItem!,
    }.values.toList();
    final unitMap = {for (final unit in units) unit.id!: unit};
    final recipeFoodIds = {
      for (final ingredient in cooked?.ingredients ?? <FoodItemInstance>[])
        ?ingredient.foodItem?.id,
    };

    final stated = StatedAmountHelper.statedNumbers(
      latestUserMessage,
      units.map((unit) => unit.name),
    );
    final messageWords = StatedAmountHelper.words(latestUserMessage).toSet();
    // Trong lượt đã nấu, số cho nguyên liệu công thức chỉ được nhận khi tin
    // nhắn có nhắc tới món đó, để số của món này không lan sang món khác.
    bool mentions(FoodItem food) =>
        StatedAmountHelper.words(food.name).any(messageWords.contains);

    final lines = <FridgeChangeLine>[];
    for (final entry in changes) {
      if (lines.length == maxLines) break;
      if (entry is! Map) continue;
      final kind = switch (entry['kind']) {
        'add' => FridgeChangeKind.add,
        'deduct' => FridgeChangeKind.deduct,
        'update' => FridgeChangeKind.update,
        'delete' => FridgeChangeKind.delete,
        _ => null,
      };
      if (kind == null) continue;
      final rawName = entry['name'];
      final name = rawName is String
          ? MealSuggestionService.flattenName(rawName)
          : '';

      final target =
          (kind == FridgeChangeKind.update || kind == FridgeChangeKind.delete)
          ? _fridgeItemByRef(entry['ref'], sent, stock)
          : null;

      if (kind == FridgeChangeKind.delete) {
        if (target == null) continue;
        final food = _foodOfRow(target, catalog);
        if (food == null) continue;
        lines.add(
          FridgeChangeLine(
            kind: FridgeChangeKind.delete,
            rawName: name.isEmpty
                ? MealSuggestionService.flattenName(food.name)
                : name,
            foodItem: food,
            quantity: target.quantity,
            measuringUnit: unitMap[target.measuringUnitId],
            rawUnit: null,
            expiry: target.expiry,
            fridgeItemId: target.id,
            stockOptions: [],
            issues: [],
          ),
        );
        continue;
      }

      final rawQuantity = entry['quantity'];
      var quantity =
          rawQuantity is num && rawQuantity.isFinite && rawQuantity > 0
          ? rawQuantity.toDouble()
          : null;
      final sameTargetQuantity =
          kind == FridgeChangeKind.update &&
          quantity != null &&
          target?.quantity != null &&
          (quantity - target!.quantity!).abs() <= 1e-9;
      if (quantity != null && !sameTargetQuantity && !stated.allows(quantity)) {
        quantity = null;
        dropped?.quantity++;
      }

      var expiry =
          (kind == FridgeChangeKind.add || kind == FridgeChangeKind.update)
          ? _expiry(entry['expiry'], today)
          : null;
      final sameTargetExpiry =
          kind == FridgeChangeKind.update &&
          expiry != null &&
          target != null &&
          VietnamDateHelper.sameDay(expiry, target.expiry);
      if (expiry != null &&
          !sameTargetExpiry &&
          !StatedAmountHelper.allowsExpiry(
            latestUserMessage,
            MealSuggestionService.vietnamDate(expiry),
          )) {
        expiry = null;
        dropped?.expiry++;
      }

      void checkMentioned(FridgeChangeLine line) {
        final food = line.foodItem;
        if (line.quantity != null &&
            food != null &&
            recipeFoodIds.contains(food.id) &&
            !mentions(food)) {
          line.quantity = null;
          dropped?.quantity++;
        }
      }

      final rawUnit = entry['unit'];
      final unitName = rawUnit is String
          ? MealSuggestionService.flattenName(rawUnit)
          : '';
      final unit = unitName.isEmpty
          ? null
          : _onlyMatch(units, unitName, (u) => u.name);

      if (kind == FridgeChangeKind.update) {
        if (target == null) continue;
        final food = _foodOfRow(target, catalog);
        if (food == null) continue;
        if (quantity != null &&
            !sameTargetQuantity &&
            recipeFoodIds.contains(food.id) &&
            !mentions(food)) {
          quantity = null;
          dropped?.quantity++;
        }
        final resolvedQuantity = quantity ?? target.quantity;
        final resolvedUnit = unitName.isEmpty
            ? unitMap[target.measuringUnitId]
            : unit;
        final resolvedExpiry = sameTargetExpiry
            ? target.expiry
            : (expiry ?? target.expiry);
        lines.add(
          FridgeChangeLine(
            kind: FridgeChangeKind.update,
            rawName: name.isEmpty
                ? MealSuggestionService.flattenName(food.name)
                : name,
            foodItem: food,
            quantity: resolvedQuantity,
            measuringUnit: resolvedUnit,
            rawUnit: unitName.isEmpty ? null : unitName,
            expiry: resolvedExpiry,
            fridgeItemId: target.id,
            stockOptions: [],
            issues: [
              if (resolvedQuantity == null ||
                  resolvedQuantity <= 0 ||
                  resolvedUnit == null)
                FridgeChangeIssue.missingAmount,
            ],
          ),
        );
        continue;
      }

      final line = FridgeChangeLine(
        kind: kind,
        rawName: name,
        quantity: quantity,
        measuringUnit: unit,
        rawUnit: unitName.isEmpty ? null : unitName,
        stockOptions: [],
        issues: [],
      );

      if (kind == FridgeChangeKind.add) {
        if (name.isEmpty) continue;
        line
          ..foodItem =
              _onlyMatch(inFridge, name, (f) => f.name) ??
              _onlyMatch(catalog, name, (f) => f.name)
          ..expiry = expiry;
        checkMentioned(line);
        line.issues.addAll([
          if (line.foodItem == null) FridgeChangeIssue.notInCatalog,
          if (line.quantity == null || unit == null)
            FridgeChangeIssue.missingAmount,
        ]);
        lines.add(line);
        continue;
      }

      // Mã `F` hợp lệ thắng tên. Không có mã thì so tên với đồ đã gửi.
      final food =
          _byRef(entry['ref'], sent) ??
          _onlyMatch(inFridge, name, (f) => f.name);
      if (food == null) {
        final known = _onlyMatch(catalog, name, (f) => f.name);
        if (known == null) continue;
        line.foodItem = known;
        checkMentioned(line);
        line.issues.add(FridgeChangeIssue.notInFridge);
        lines.add(line);
        continue;
      }
      line.foodItem = food;
      checkMentioned(line);
      _fillStock(line, stock, unitMap, today);
      lines.add(line);
    }

    final missing = <String>{};
    if (cooked != null) {
      // Người dùng nói rõ định lượng thì dòng đó thay dòng từ công thức. Dòng
      // AI không có số lượng cho cùng món thì nhường lại cho công thức.
      lines.removeWhere(
        (l) =>
            l.kind == FridgeChangeKind.deduct &&
            l.quantity == null &&
            recipeFoodIds.contains(l.foodItem?.id),
      );
      final listed = {
        for (final line in lines)
          if (line.kind == FridgeChangeKind.deduct) ?line.foodItem?.id,
      };
      final foods = {for (final food in catalog) food.id!: food};
      for (final ingredient in cooked.ingredients) {
        final food = foods[ingredient.foodItem?.id];
        if (food == null || listed.contains(food.id)) continue;
        final amount = ingredient.quantity;
        final unit = unitMap[ingredient.measuringUnit?.id];
        final line = FridgeChangeLine(
          kind: FridgeChangeKind.deduct,
          rawName: MealSuggestionService.flattenName(food.name),
          foodItem: food,
          quantity: amount.isFinite && amount > 0 ? amount : null,
          measuringUnit: unit,
          stockOptions: [],
          issues: [],
        );
        _fillStock(line, stock, unitMap, today);
        if (line.issues.contains(FridgeChangeIssue.notInFridge)) {
          missing.add(line.rawName);
        } else if (lines.length < maxLines) {
          lines.add(line);
        }
      }
    }

    if (lines.isEmpty) return null;
    return FridgeChangeProposal(
      familyGroupId: familyGroupId,
      lines: lines,
      recipeName: cooked == null
          ? null
          : MealSuggestionService.flattenName(cooked.name),
      missingFromFridge: missing.toList(),
    );
  }

  static FoodItem? _byRef(Object? ref, List<FridgeItem> sent) {
    if (ref is! String) return null;
    final match = RegExp(r'^F([1-9]\d{0,3})$').firstMatch(ref.trim());
    if (match == null) return null;
    final index = int.parse(match[1]!) - 1;
    return index < sent.length ? sent[index].foodItem : null;
  }

  static FridgeItem? _fridgeItemByRef(
    Object? ref,
    List<FridgeItem> sent,
    List<FridgeItem> stock,
  ) {
    if (ref is! String) return null;
    final match = RegExp(r'^F([1-9]\d{0,3})$').firstMatch(ref.trim());
    if (match == null) return null;
    final index = int.parse(match[1]!) - 1;
    if (index >= sent.length) return null;
    final id = sent[index].id;
    if (id == null) return null;
    for (final row in stock) {
      if (row.id == id) return row;
    }
    return null;
  }

  static FoodItem? _foodOfRow(FridgeItem row, List<FoodItem> catalog) {
    if (row.foodItem != null) return row.foodItem;
    for (final food in catalog) {
      if (food.id == row.foodItemId) return food;
    }
    return null;
  }

  /// Điền các dòng tủ chọn được, dòng chọn sẵn và cảnh báo của một dòng trừ.
  void _fillStock(
    FridgeChangeLine line,
    List<FridgeItem> stock,
    Map<UuidValue, MeasuringUnit> unitMap,
    DateTime today,
  ) {
    final rows = [
      for (final row in stock)
        if (row.foodItemId == line.foodItem!.id &&
            (row.quantity ?? 0) > 0 &&
            unitMap.containsKey(row.measuringUnitId))
          row,
    ]..sort(FridgeDeduction.compareRows);
    if (rows.isEmpty) {
      line.issues.add(FridgeChangeIssue.notInFridge);
      return;
    }

    // Chưa quá hạn và hạn sớm nhất, rồi tới quá hạn, rồi dòng không hạn.
    final chosen = rows.firstWhere(
      (row) =>
          row.expiry != null &&
          !MealSuggestionService.vietnamDate(row.expiry!).isBefore(today),
      orElse: () => rows.first,
    );
    line
      ..fridgeItemId = chosen.id
      ..stockOptions = [
        for (final row in rows)
          FridgeStockOption(
            fridgeItemId: row.id!,
            quantity: row.quantity!,
            measuringUnit: unitMap[row.measuringUnitId]!,
            expiry: row.expiry,
          ),
      ];

    final quantity = line.quantity;
    final unit = line.measuringUnit;
    if (quantity == null || unit == null) {
      line.issues.add(FridgeChangeIssue.missingAmount);
      return;
    }
    final chosenUnit = unitMap[chosen.measuringUnitId]!;
    if (UnitConversionHelper.convert(quantity, unit, chosenUnit, unitMap) ==
        null) {
      line.issues.add(FridgeChangeIssue.unitMismatch);
      return;
    }
    var available = 0.0;
    for (final row in rows) {
      available +=
          UnitConversionHelper.convert(
            row.quantity!,
            unitMap[row.measuringUnitId]!,
            unit,
            unitMap,
          ) ??
          0;
    }
    if (quantity - available > FridgeDeduction.epsilon) {
      line.issues.add(FridgeChangeIssue.overDeduct);
    }
  }

  /// Phần tử duy nhất có tên khớp; khớp nhiều hơn một thì coi như không khớp.
  static T? _onlyMatch<T>(
    List<T> values,
    String name,
    String Function(T) nameOf,
  ) {
    final matches = values
        .where((v) => StringHelper.equalsNormalized(nameOf(v), name))
        .take(2)
        .toList();
    return matches.length == 1 ? matches.single : null;
  }

  /// `yyyy-MM-dd` từ hôm nay trở đi, đổi thành 00:00 giờ Việt Nam (UTC).
  static DateTime? _expiry(Object? value, DateTime today) {
    if (value is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final date = DateTime.utc(year, month, day);
    // `DateTime.utc` tự cuộn ngày sai (31/02), nên so lại.
    if (date.month != month || date.day != day || date.isBefore(today)) {
      return null;
    }
    return VietnamDateHelper.startOfDayOf(date);
  }
}
