import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stock_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ quản lý thực phẩm trong tủ lạnh gia đình ([FridgeItem]).
///
/// Service giữ mọi luật của dòng tủ: kiểm dữ liệu, ghi giao dịch cho thống kê
/// và đồng bộ lời nhắc hạn qua [FridgeStockService]. Việc kiểm quyền thành viên
/// gia đình thuộc về endpoint (qua `FamilyAccess`).
class FridgeItemService {
  static const _notFoundMessage = 'Thực phẩm không tồn tại trong tủ lạnh.';

  FridgeItemService({FridgeStockService? stock})
    : _stock = stock ?? FridgeStockService();

  final FridgeStockService _stock;

  /// Lấy danh sách thực phẩm trong tủ lạnh của nhóm gia đình [familyGroupId].
  Future<List<FridgeItem>> listForFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) {
    return FridgeItem.db.find(
      session,
      where: (t) => t.familyId.equals(familyGroupId),
      include: FridgeItem.include(
        foodItem: FoodItem.include(),
        measuringUnit: MeasuringUnit.include(),
      ),
      orderBy: (t) => t.createdAt,
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
  }

  /// Đồ trong tủ cho trợ lý AI, hạn gần nhất trước, món không ghi hạn ở cuối,
  /// tối đa [limit] món (`null` là lấy hết).
  ///
  /// Không qua [PaginationHelper] vì helper chặn ở 100, và sắp xếp trong Dart
  /// vì `orderBy` không đặt được giá trị rỗng xuống cuối.
  Future<List<FridgeItem>> listForAssistant(
    Session session,
    UuidValue familyGroupId, {
    int? limit = 200,
  }) async {
    final items = await FridgeItem.db.find(
      session,
      where: (t) => t.familyId.equals(familyGroupId),
      include: FridgeItem.include(
        foodItem: FoodItem.include(),
        measuringUnit: MeasuringUnit.include(),
      ),
      orderBy: (t) => t.createdAt,
    );
    items.removeWhere((item) => item.foodItem == null);
    items.sort((a, b) {
      final first = a.expiry;
      final second = b.expiry;
      if (first == null) return second == null ? 0 : 1;
      if (second == null) return -1;
      return first.compareTo(second);
    });
    return limit == null ? items : items.take(limit).toList();
  }

  /// Lấy chi tiết thực phẩm trong tủ lạnh theo [id].
  Future<FridgeItem?> getById(Session session, UuidValue id) {
    return FridgeItem.db.findById(
      session,
      id,
      include: FridgeItem.include(
        family: FamilyGroup.include(),
        foodItem: FoodItem.include(),
        measuringUnit: MeasuringUnit.include(),
      ),
    );
  }

  /// Như [getById] nhưng ném [NotFoundException] khi không có dòng.
  Future<FridgeItem> requireById(Session session, UuidValue id) async {
    final item = await getById(session, id);
    if (item == null) throw const NotFoundException(_notFoundMessage);
    return item;
  }

  /// Gia đình sở hữu dòng [id], để endpoint kiểm quyền trước khi sửa hay xóa.
  ///
  /// Ném [ValidationException] khi [id] là null, [NotFoundException] khi không
  /// có dòng.
  Future<UuidValue> familyIdOf(Session session, UuidValue? id) async {
    if (id == null) throw const ValidationException('ID không được để trống.');
    return (await requireById(session, id)).familyId;
  }

  /// Thêm thực phẩm vào tủ lạnh.
  ///
  /// Ghi giao dịch thống kê, và nếu có hạn thì lên lịch nhắc cho mọi thành viên
  /// hiện tại của gia đình.
  Future<FridgeItem> create(Session session, FridgeItem item) async {
    await _validate(session, item);
    final created = await FridgeItem.db.insertRow(
      session,
      item.copyWith(expiry: VietnamDateHelper.startOfDay(item.expiry)),
    );

    await _stock.logTransaction(
      session,
      familyId: created.familyId,
      foodItemId: created.foodItemId,
      measuringUnitId: created.measuringUnitId,
      quantityChange: created.quantity ?? 0,
    );

    if (created.expiry != null) {
      await _stock.scheduleExpiryReminders(
        session,
        familyId: created.familyId,
        itemId: created.id!,
        foodName: await _foodName(session, created.foodItemId),
        expiry: created.expiry!,
      );
    }

    return created;
  }

  /// Cập nhật thông tin thực phẩm trong tủ lạnh.
  ///
  /// Chỉ cập nhật: `foodItemId`, `quantity`, `measuringUnitId`, `expiry`.
  /// Ghi giao dịch theo phần chênh số lượng, và dời lời nhắc khi đổi ngày hạn.
  Future<FridgeItem> update(Session session, FridgeItem item) async {
    final id = item.id;
    if (id == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final existing = await _requireRow(session, id);
    await _validate(session, item);

    final updated = await FridgeItem.db.updateRow(
      session,
      existing.copyWith(
        foodItemId: item.foodItemId,
        quantity: item.quantity,
        measuringUnitId: item.measuringUnitId,
        expiry: VietnamDateHelper.startOfDay(item.expiry),
      ),
      columns: (t) => [
        t.foodItemId,
        t.quantity,
        t.measuringUnitId,
        t.expiry,
      ],
    );

    await _logUpdateTransactions(session, existing, updated);
    await _syncReminders(session, existing, updated);
    return updated;
  }

  /// Xóa thực phẩm khỏi tủ lạnh theo [id], cùng lời nhắc hạn của nó.
  Future<bool> delete(Session session, UuidValue id) async {
    final existing = await _requireRow(session, id);

    if (existing.expiry != null) {
      await _stock.deleteExpiryReminders(
        session,
        familyId: existing.familyId,
        itemId: existing.id!,
      );
    }

    await _stock.logTransaction(
      session,
      familyId: existing.familyId,
      foodItemId: existing.foodItemId,
      measuringUnitId: existing.measuringUnitId,
      quantityChange: -(existing.quantity ?? 0),
    );

    final deleted = await FridgeItem.db.deleteRow(session, existing);
    return deleted.id != null;
  }

  /// Dòng tủ không kèm quan hệ, để kết quả trả về giữ nguyên như trước.
  Future<FridgeItem> _requireRow(Session session, UuidValue id) async {
    final row = await FridgeItem.db.findById(session, id);
    if (row == null) throw const NotFoundException(_notFoundMessage);
    return row;
  }

  Future<void> _logUpdateTransactions(
    Session session,
    FridgeItem existing,
    FridgeItem updated,
  ) async {
    final oldQty = existing.quantity ?? 0;
    final newQty = updated.quantity ?? 0;

    if (existing.foodItemId == updated.foodItemId &&
        existing.measuringUnitId == updated.measuringUnitId) {
      await _stock.logTransaction(
        session,
        familyId: updated.familyId,
        foodItemId: updated.foodItemId,
        measuringUnitId: updated.measuringUnitId,
        quantityChange: newQty - oldQty,
      );
      return;
    }

    await _stock.logTransaction(
      session,
      familyId: existing.familyId,
      foodItemId: existing.foodItemId,
      measuringUnitId: existing.measuringUnitId,
      quantityChange: -oldQty,
    );
    await _stock.logTransaction(
      session,
      familyId: updated.familyId,
      foodItemId: updated.foodItemId,
      measuringUnitId: updated.measuringUnitId,
      quantityChange: newQty,
    );
  }

  Future<void> _syncReminders(
    Session session,
    FridgeItem existing,
    FridgeItem updated,
  ) async {
    // So theo ngày: dòng cũ có thể chưa làm tròn về 00:00 giờ Việt Nam.
    if (VietnamDateHelper.sameDay(existing.expiry, updated.expiry)) return;

    final foodName = await _foodName(session, existing.foodItemId);
    if (existing.expiry != null) {
      await _stock.deleteExpiryReminders(
        session,
        familyId: existing.familyId,
        itemId: existing.id!,
      );
    }

    if (updated.expiry != null) {
      await _stock.scheduleExpiryReminders(
        session,
        familyId: updated.familyId,
        itemId: updated.id!,
        foodName: foodName,
        expiry: updated.expiry!,
      );
    }
  }

  Future<String> _foodName(Session session, UuidValue foodItemId) async {
    final food = await FoodItem.db.findById(session, foodItemId);
    return food?.name ?? 'Thực phẩm';
  }

  Future<void> _validate(Session session, FridgeItem item) async {
    if (item.quantity == null || item.quantity! <= 0) {
      throw const ValidationException('Số lượng phải lớn hơn 0.');
    }

    final food = await FoodItem.db.findById(session, item.foodItemId);
    if (food == null) {
      throw const ValidationException('Thực phẩm không tồn tại.');
    }

    final unit = await MeasuringUnit.db.findById(session, item.measuringUnitId);
    if (unit == null) {
      throw const ValidationException('Đơn vị đo lường không tồn tại.');
    }
  }
}
