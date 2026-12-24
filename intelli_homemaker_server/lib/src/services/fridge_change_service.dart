import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/unit_conversion_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/fridge_deduction.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stock_service.dart';
import 'package:serverpod/serverpod.dart';

/// Ghi các thay đổi tủ người dùng đã xác nhận: tất cả hoặc không gì, và mỗi
/// `applyKey` chỉ ghi một lần. Người gọi phải đã được kiểm tra là thành viên.
class FridgeChangeService {
  FridgeChangeService({FridgeStockService? stock})
    : _stock = stock ?? FridgeStockService();

  static const int maxLines = 20;

  final FridgeStockService _stock;

  Future<FridgeChangeResult> apply(
    Session session, {
    required int appUserId,
    required UuidValue familyGroupId,
    required UuidValue applyKey,
    required List<FridgeChangeInput> lines,
  }) async {
    _checkLines(lines);

    final previous = await _previousResult(
      session,
      applyKey,
      appUserId: appUserId,
      familyGroupId: familyGroupId,
    );
    if (previous != null) return previous;

    try {
      return await session.db.transaction((transaction) async {
        // Chèn trước tiên: yêu cầu thứ hai cùng khóa sẽ chờ ở khóa chính.
        final record = await FridgeChatApply.db.insertRow(
          session,
          FridgeChatApply(
            id: applyKey,
            appUserId: appUserId,
            familyId: familyGroupId,
            addedCount: 0,
            deductedCount: 0,
            removedCount: 0,
            updatedCount: 0,
          ),
          transaction: transaction,
        );

        final foodNames = await _checkReferences(session, lines, transaction);
        final needsUnits = lines.any(
          (l) =>
              l.kind == FridgeChangeKind.deduct ||
              l.kind == FridgeChangeKind.update,
        );
        final unitMap = needsUnits
            ? {
                for (final unit in await MeasuringUnit.db.find(
                  session,
                  transaction: transaction,
                ))
                  unit.id!: unit,
              }
            : const <UuidValue, MeasuringUnit>{};

        final byId = await _lockRows(
          session,
          lines,
          familyGroupId: familyGroupId,
          transaction: transaction,
        );
        _checkGoneRows(
          lines,
          byId: byId,
          familyGroupId: familyGroupId,
          unitMap: unitMap,
        );

        final deletedCount = await _applyDeletes(
          session,
          lines,
          familyGroupId: familyGroupId,
          byId: byId,
          transaction: transaction,
        );
        final updatedCount = await _applyUpdates(
          session,
          lines,
          familyGroupId: familyGroupId,
          byId: byId,
          foodNames: foodNames,
          unitMap: unitMap,
          transaction: transaction,
        );

        // Trừ trước khi thêm, để dòng vừa thêm không bị trừ ngay trong cùng gói.
        final deducted = await _deduct(
          session,
          lines,
          familyGroupId: familyGroupId,
          byId: byId,
          unitMap: unitMap,
          transaction: transaction,
        );

        var added = 0;
        for (final line in lines) {
          if (line.kind != FridgeChangeKind.add) continue;
          await _add(
            session,
            line,
            familyGroupId: familyGroupId,
            foodName: foodNames[line.foodItemId]!,
            transaction: transaction,
          );
          added++;
        }

        final removedCount = deducted.removed + deletedCount;
        await FridgeChatApply.db.updateRow(
          session,
          record.copyWith(
            addedCount: added,
            deductedCount: deducted.rows,
            removedCount: removedCount,
            updatedCount: updatedCount,
          ),
          transaction: transaction,
        );
        return FridgeChangeResult(
          addedCount: added,
          deductedCount: deducted.rows,
          removedCount: removedCount,
          updatedCount: updatedCount,
          alreadyApplied: false,
        );
      });
    } on DatabaseUniqueViolationException {
      // Một yêu cầu song song cùng khóa vừa ghi xong.
      final winner = await _previousResult(
        session,
        applyKey,
        appUserId: appUserId,
        familyGroupId: familyGroupId,
      );
      if (winner == null) rethrow;
      return winner;
    }
  }

  /// `null` khi khóa chưa dùng.
  Future<FridgeChangeResult?> _previousResult(
    Session session,
    UuidValue applyKey, {
    required int appUserId,
    required UuidValue familyGroupId,
  }) async {
    final record = await FridgeChatApply.db.findById(session, applyKey);
    if (record == null) return null;
    if (record.appUserId != appUserId || record.familyId != familyGroupId) {
      throw FridgeChangeException(
        code: FridgeChangeErrorCode.keyConflict,
        message: 'Thẻ này không còn dùng được. Bạn hỏi lại trợ lý nhé.',
        lineIndexes: [],
      );
    }
    return FridgeChangeResult(
      addedCount: record.addedCount,
      deductedCount: record.deductedCount,
      removedCount: record.removedCount,
      updatedCount: record.updatedCount,
      alreadyApplied: true,
    );
  }

  /// Kiểm tra không cần cơ sở dữ liệu.
  void _checkLines(List<FridgeChangeInput> lines) {
    if (lines.isEmpty || lines.length > maxLines) {
      throw _invalidLine([]);
    }
    final bad = [
      for (final (index, line) in lines.indexed)
        if (!_isValidLine(line)) index,
    ];
    if (bad.isNotEmpty) throw _invalidLine(bad);
  }

  bool _isValidLine(FridgeChangeInput line) {
    if (!line.quantity.isFinite) return false;
    return switch (line.kind) {
      FridgeChangeKind.add => line.fridgeItemId == null && line.quantity > 0,
      FridgeChangeKind.deduct ||
      FridgeChangeKind.update => line.fridgeItemId != null && line.quantity > 0,
      FridgeChangeKind.delete =>
        line.fridgeItemId != null && line.quantity >= 0,
    };
  }

  /// Món và đơn vị của mọi dòng phải tồn tại. Trả về tên món theo id.
  Future<Map<UuidValue, String>> _checkReferences(
    Session session,
    List<FridgeChangeInput> lines,
    Transaction transaction,
  ) async {
    final foods = await FoodItem.db.find(
      session,
      where: (t) =>
          t.id.inSet(<UuidValue>{for (final l in lines) l.foodItemId}),
      transaction: transaction,
    );
    final units = await MeasuringUnit.db.find(
      session,
      where: (t) =>
          t.id.inSet(<UuidValue>{for (final l in lines) l.measuringUnitId}),
      transaction: transaction,
    );
    final names = {for (final food in foods) food.id!: food.name};
    final unitIds = {for (final unit in units) unit.id!};
    final bad = [
      for (final (index, line) in lines.indexed)
        if (!names.containsKey(line.foodItemId) ||
            !unitIds.contains(line.measuringUnitId))
          index,
    ];
    if (bad.isNotEmpty) throw _invalidLine(bad);
    return names;
  }

  Future<void> _add(
    Session session,
    FridgeChangeInput line, {
    required UuidValue familyGroupId,
    required String foodName,
    required Transaction transaction,
  }) async {
    final expiry = VietnamDateHelper.startOfDay(line.expiry);
    final created = await FridgeItem.db.insertRow(
      session,
      FridgeItem(
        familyId: familyGroupId,
        foodItemId: line.foodItemId,
        quantity: line.quantity,
        measuringUnitId: line.measuringUnitId,
        expiry: expiry,
      ),
      transaction: transaction,
    );
    await _stock.logTransaction(
      session,
      familyId: familyGroupId,
      foodItemId: line.foodItemId,
      measuringUnitId: line.measuringUnitId,
      quantityChange: line.quantity,
      transaction: transaction,
    );
    if (expiry != null) {
      await _stock.scheduleExpiryReminders(
        session,
        familyId: familyGroupId,
        itemId: created.id!,
        foodName: foodName,
        expiry: expiry,
        transaction: transaction,
      );
    }
  }

  /// Khóa mọi dòng tủ liên quan theo id tăng dần để tránh deadlock.
  /// Không dùng `include` cùng với `FOR UPDATE`.
  Future<Map<UuidValue, FridgeItem>> _lockRows(
    Session session,
    List<FridgeChangeInput> lines, {
    required UuidValue familyGroupId,
    required Transaction transaction,
  }) async {
    final deductFoodIds = <UuidValue>{
      for (final line in lines)
        if (line.kind == FridgeChangeKind.deduct) line.foodItemId,
    };
    final targetIds = <UuidValue>{
      for (final line in lines)
        if (line.kind == FridgeChangeKind.update ||
            line.kind == FridgeChangeKind.delete)
          line.fridgeItemId!,
    };
    if (deductFoodIds.isEmpty && targetIds.isEmpty) return {};

    final rows = await FridgeItem.db.find(
      session,
      where: (t) {
        if (deductFoodIds.isNotEmpty && targetIds.isNotEmpty) {
          return (t.familyId.equals(familyGroupId) &
                  t.foodItemId.inSet(deductFoodIds)) |
              t.id.inSet(targetIds);
        }
        if (deductFoodIds.isNotEmpty) {
          return t.familyId.equals(familyGroupId) &
              t.foodItemId.inSet(deductFoodIds);
        }
        return t.id.inSet(targetIds);
      },
      orderBy: (t) => t.id,
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    return {for (final row in rows) row.id!: row};
  }

  void _checkGoneRows(
    List<FridgeChangeInput> lines, {
    required Map<UuidValue, FridgeItem> byId,
    required UuidValue familyGroupId,
    required Map<UuidValue, MeasuringUnit> unitMap,
  }) {
    final gone = <int>[];
    for (final (index, line) in lines.indexed) {
      switch (line.kind) {
        case FridgeChangeKind.add:
          break;
        case FridgeChangeKind.update:
        case FridgeChangeKind.delete:
          final row = byId[line.fridgeItemId];
          if (row == null ||
              row.familyId != familyGroupId ||
              (line.kind == FridgeChangeKind.update &&
                  row.foodItemId != line.foodItemId)) {
            gone.add(index);
          }
        case FridgeChangeKind.deduct:
          final row = byId[line.fridgeItemId];
          if (row == null ||
              row.familyId != familyGroupId ||
              row.foodItemId != line.foodItemId ||
              row.quantity == null ||
              UnitConversionHelper.convert(
                    line.quantity,
                    unitMap[line.measuringUnitId]!,
                    unitMap[row.measuringUnitId]!,
                    unitMap,
                  ) ==
                  null) {
            gone.add(index);
          }
      }
    }
    if (gone.isNotEmpty) throw _rowGone(gone);
  }

  Future<int> _applyDeletes(
    Session session,
    List<FridgeChangeInput> lines, {
    required UuidValue familyGroupId,
    required Map<UuidValue, FridgeItem> byId,
    required Transaction transaction,
  }) async {
    var removed = 0;
    for (final (index, line) in lines.indexed) {
      if (line.kind != FridgeChangeKind.delete) continue;
      final existing = byId.remove(line.fridgeItemId);
      if (existing == null || existing.familyId != familyGroupId) {
        throw _rowGone([index]);
      }
      if (existing.expiry != null) {
        await _stock.deleteExpiryReminders(
          session,
          familyId: familyGroupId,
          itemId: existing.id!,
          transaction: transaction,
        );
      }
      await _stock.logTransaction(
        session,
        familyId: familyGroupId,
        foodItemId: existing.foodItemId,
        measuringUnitId: existing.measuringUnitId,
        quantityChange: -(existing.quantity ?? 0),
        transaction: transaction,
      );
      await FridgeItem.db.deleteRow(
        session,
        existing,
        transaction: transaction,
      );
      removed++;
    }
    return removed;
  }

  Future<int> _applyUpdates(
    Session session,
    List<FridgeChangeInput> lines, {
    required UuidValue familyGroupId,
    required Map<UuidValue, FridgeItem> byId,
    required Map<UuidValue, String> foodNames,
    required Map<UuidValue, MeasuringUnit> unitMap,
    required Transaction transaction,
  }) async {
    var updatedCount = 0;
    for (final (index, line) in lines.indexed) {
      if (line.kind != FridgeChangeKind.update) continue;
      final existing = byId[line.fridgeItemId];
      if (existing == null ||
          existing.familyId != familyGroupId ||
          existing.foodItemId != line.foodItemId) {
        throw _rowGone([index]);
      }

      final newExpiry = VietnamDateHelper.startOfDay(line.expiry);
      final updated = existing.copyWith(
        quantity: line.quantity,
        measuringUnitId: line.measuringUnitId,
        expiry: newExpiry,
      );
      await FridgeItem.db.updateRow(
        session,
        updated,
        columns: (t) => [t.quantity, t.measuringUnitId, t.expiry],
        transaction: transaction,
      );
      byId[existing.id!] = updated;

      await _logUpdateTransactions(
        session,
        familyGroupId: familyGroupId,
        existing: existing,
        newQuantity: line.quantity,
        newUnitId: line.measuringUnitId,
        unitMap: unitMap,
        transaction: transaction,
      );

      if (!VietnamDateHelper.sameDay(existing.expiry, newExpiry)) {
        if (existing.expiry != null) {
          await _stock.deleteExpiryReminders(
            session,
            familyId: familyGroupId,
            itemId: existing.id!,
            transaction: transaction,
          );
        }
        if (newExpiry != null) {
          await _stock.scheduleExpiryReminders(
            session,
            familyId: familyGroupId,
            itemId: existing.id!,
            foodName: foodNames[existing.foodItemId]!,
            expiry: newExpiry,
            transaction: transaction,
          );
        }
      }
      updatedCount++;
    }
    return updatedCount;
  }

  Future<void> _logUpdateTransactions(
    Session session, {
    required UuidValue familyGroupId,
    required FridgeItem existing,
    required double newQuantity,
    required UuidValue newUnitId,
    required Map<UuidValue, MeasuringUnit> unitMap,
    required Transaction transaction,
  }) async {
    final oldQty = existing.quantity ?? 0;
    if (existing.measuringUnitId == newUnitId) {
      await _stock.logTransaction(
        session,
        familyId: familyGroupId,
        foodItemId: existing.foodItemId,
        measuringUnitId: newUnitId,
        quantityChange: newQuantity - oldQty,
        transaction: transaction,
      );
      return;
    }

    final oldUnit = unitMap[existing.measuringUnitId];
    final newUnit = unitMap[newUnitId]!;
    final convertedOld = oldUnit == null
        ? null
        : UnitConversionHelper.convert(oldQty, oldUnit, newUnit, unitMap);
    if (convertedOld != null) {
      await _stock.logTransaction(
        session,
        familyId: familyGroupId,
        foodItemId: existing.foodItemId,
        measuringUnitId: newUnitId,
        quantityChange: newQuantity - convertedOld,
        transaction: transaction,
      );
      return;
    }

    await _stock.logTransaction(
      session,
      familyId: familyGroupId,
      foodItemId: existing.foodItemId,
      measuringUnitId: existing.measuringUnitId,
      quantityChange: -oldQty,
      transaction: transaction,
    );
    await _stock.logTransaction(
      session,
      familyId: familyGroupId,
      foodItemId: existing.foodItemId,
      measuringUnitId: newUnitId,
      quantityChange: newQuantity,
      transaction: transaction,
    );
  }

  /// Trừ các dòng tủ đã khóa. Trả về số dòng tủ bị trừ và bị xóa.
  Future<({int rows, int removed})> _deduct(
    Session session,
    List<FridgeChangeInput> lines, {
    required UuidValue familyGroupId,
    required Map<UuidValue, FridgeItem> byId,
    required Map<UuidValue, MeasuringUnit> unitMap,
    required Transaction transaction,
  }) async {
    final deductions = [
      for (final (index, line) in lines.indexed)
        if (line.kind == FridgeChangeKind.deduct) (index: index, line: line),
    ];
    if (deductions.isEmpty) return (rows: 0, removed: 0);

    final deductFoodIds = {for (final d in deductions) d.line.foodItemId};
    final gone = <int>[
      for (final d in deductions)
        if (byId[d.line.fridgeItemId] == null ||
            byId[d.line.fridgeItemId]!.familyId != familyGroupId ||
            byId[d.line.fridgeItemId]!.foodItemId != d.line.foodItemId ||
            byId[d.line.fridgeItemId]!.quantity == null ||
            UnitConversionHelper.convert(
                  d.line.quantity,
                  unitMap[d.line.measuringUnitId]!,
                  unitMap[byId[d.line.fridgeItemId]!.measuringUnitId]!,
                  unitMap,
                ) ==
                null)
          d.index,
    ];
    if (gone.isNotEmpty) throw _rowGone(gone);

    final locked = [
      for (final row in byId.values)
        if (row.familyId == familyGroupId &&
            deductFoodIds.contains(row.foodItemId))
          row,
    ]..sort(FridgeDeduction.compareRows);
    final remaining = {for (final row in locked) row.id!: row.quantity ?? 0};
    final touched = <UuidValue>{};
    for (final d in deductions) {
      final chosen = byId[d.line.fridgeItemId]!;
      final takes = FridgeDeduction.allocate(
        quantity: d.line.quantity,
        unit: unitMap[d.line.measuringUnitId]!,
        rows: [
          chosen,
          for (final row in locked)
            if (row.foodItemId == d.line.foodItemId && row.id != chosen.id) row,
        ],
        remaining: remaining,
        unitMap: unitMap,
      );
      for (final take in takes) {
        final row = byId[take.rowId]!;
        touched.add(take.rowId);
        await _stock.logTransaction(
          session,
          familyId: familyGroupId,
          foodItemId: row.foodItemId,
          measuringUnitId: row.measuringUnitId,
          quantityChange: -take.amount,
          transaction: transaction,
        );
      }
    }

    var removed = 0;
    for (final id in touched) {
      final row = byId[id]!;
      final left = remaining[id]!;
      if (left < FridgeDeduction.epsilon) {
        if (row.expiry != null) {
          await _stock.deleteExpiryReminders(
            session,
            familyId: familyGroupId,
            itemId: id,
            transaction: transaction,
          );
        }
        await FridgeItem.db.deleteRow(session, row, transaction: transaction);
        removed++;
      } else {
        await FridgeItem.db.updateRow(
          session,
          row.copyWith(quantity: left),
          columns: (t) => [t.quantity],
          transaction: transaction,
        );
      }
    }
    return (rows: touched.length, removed: removed);
  }

  FridgeChangeException _rowGone(List<int> indexes) => FridgeChangeException(
    code: FridgeChangeErrorCode.rowGone,
    message: 'Tủ đã thay đổi. Bạn chọn dòng tủ khác hoặc bỏ dòng này.',
    lineIndexes: indexes,
  );

  FridgeChangeException _invalidLine(List<int> indexes) =>
      FridgeChangeException(
        code: FridgeChangeErrorCode.invalidLine,
        message: 'Có dòng chưa hợp lệ. Bạn kiểm tra lại món, số lượng, đơn vị.',
        lineIndexes: indexes,
      );
}
