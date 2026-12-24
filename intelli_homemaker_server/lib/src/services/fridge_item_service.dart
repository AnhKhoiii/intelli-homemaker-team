import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ quản lý thực phẩm trong tủ lạnh gia đình ([FridgeItem]).
///
/// Service chỉ bảo vệ các invariant của dữ liệu và truy vấn DB;
/// việc kiểm tra quyền thành viên gia đình và tạo thông báo nhắc hạn
/// thuộc về tầng Endpoint.
class FridgeItemService {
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

  /// Thêm thực phẩm vào tủ lạnh.
  Future<FridgeItem> create(Session session, FridgeItem item) async {
    await _validate(session, item);
    return FridgeItem.db.insertRow(
      session,
      item.copyWith(expiry: VietnamDateHelper.startOfDay(item.expiry)),
    );
  }

  /// Cập nhật thông tin thực phẩm trong tủ lạnh.
  ///
  /// Chỉ cập nhật: `foodItemId`, `quantity`, `measuringUnitId`, `expiry`.
  Future<FridgeItem> update(Session session, FridgeItem item) async {
    if (item.id == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final existing = await FridgeItem.db.findById(session, item.id!);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _validate(session, item);

    final updated = existing.copyWith(
      foodItemId: item.foodItemId,
      quantity: item.quantity,
      measuringUnitId: item.measuringUnitId,
      expiry: VietnamDateHelper.startOfDay(item.expiry),
    );

    return FridgeItem.db.updateRow(
      session,
      updated,
      columns: (t) => [
        t.foodItemId,
        t.quantity,
        t.measuringUnitId,
        t.expiry,
      ],
    );
  }

  /// Xóa thực phẩm khỏi tủ lạnh theo [id].
  Future<bool> delete(Session session, UuidValue id) async {
    final existing = await FridgeItem.db.findById(session, id);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    final deleted = await FridgeItem.db.deleteRow(session, existing);
    return deleted.id != null;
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
