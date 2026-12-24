import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_change_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_item_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stock_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API quản lý thực phẩm trong tủ lạnh gia đình ([FridgeItem]).
///
/// Yêu cầu đăng nhập. Mọi thành viên trong nhóm gia đình đều có quyền xem, thêm,
/// sửa và xóa thực phẩm trong tủ lạnh của nhóm.
class FridgeItemEndpoint extends Endpoint {
  final FridgeItemService _fridgeItems = FridgeItemService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();
  final FridgeStockService _stock = FridgeStockService();
  final FridgeChangeService _changes = FridgeChangeService();

  @override
  bool get requireLogin => true;

  /// Lấy danh sách thực phẩm trong tủ lạnh của nhóm gia đình [familyGroupId].
  Future<List<FridgeItem>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, familyGroupId, currentUser.id!);

    return _fridgeItems.listForFamily(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết thực phẩm trong tủ lạnh theo [id].
  Future<FridgeItem> getById(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final item = await _fridgeItems.getById(session, id);
    if (item == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, item.familyId, currentUser.id!);
    return item;
  }

  /// Thêm thực phẩm vào tủ lạnh.
  ///
  /// Nếu thực phẩm có hạn sử dụng (`expiry`), hệ thống sẽ tự động lên lịch thông báo
  /// nhắc hết hạn cho tất cả thành viên hiện tại trong nhóm gia đình.
  Future<FridgeItem> create(Session session, FridgeItem item) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, item.familyId, currentUser.id!);

    final created = await _fridgeItems.create(session, item);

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

  /// Cập nhật thực phẩm trong tủ lạnh.
  /// Tự động đồng bộ lại lịch thông báo nhắc hết hạn nếu hạn sử dụng thay đổi.
  Future<FridgeItem> update(Session session, FridgeItem item) async {
    final itemId = item.id;
    if (itemId == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _fridgeItems.getById(session, itemId);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, existing.familyId, currentUser.id!);
    final updated = await _fridgeItems.update(session, item);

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
    } else {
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

    // So theo ngày: dòng cũ có thể chưa làm tròn về 00:00 giờ Việt Nam.
    if (!VietnamDateHelper.sameDay(existing.expiry, updated.expiry)) {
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

    return updated;
  }

  /// Xóa thực phẩm khỏi tủ lạnh theo [id].
  /// Tự động xóa thông báo nhắc hết hạn tương ứng.
  Future<bool> delete(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _fridgeItems.getById(session, id);
    if (existing == null) {
      throw const NotFoundException('Thực phẩm không tồn tại trong tủ lạnh.');
    }

    await _requireMembership(session, existing.familyId, currentUser.id!);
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

    return _fridgeItems.delete(session, id);
  }

  /// Ghi các thay đổi người dùng đã xác nhận trên thẻ trong chat.
  ///
  /// Gọi lại với cùng [applyKey] không ghi thêm gì. Lỗi tới app dưới dạng
  /// [FridgeChangeException].
  Future<FridgeChangeResult> applyChanges(
    Session session,
    UuidValue familyGroupId,
    UuidValue applyKey,
    List<FridgeChangeInput> lines,
  ) async {
    var result = 'error';
    int? appUserId;
    var counts = (added: 0, deducted: 0, removed: 0, updated: 0);
    try {
      final currentUser = await _requireCurrentAppUser(session);
      appUserId = currentUser.id!;
      if (!await _familyGroups.isMember(session, familyGroupId, appUserId)) {
        throw FridgeChangeException(
          code: FridgeChangeErrorCode.notMember,
          message: 'Bạn không còn là thành viên của gia đình này.',
          lineIndexes: [],
        );
      }
      final applied = await _changes.apply(
        session,
        appUserId: appUserId,
        familyGroupId: familyGroupId,
        applyKey: applyKey,
        lines: lines,
      );
      result = applied.alreadyApplied ? 'alreadyApplied' : 'ok';
      counts = (
        added: applied.addedCount,
        deducted: applied.deductedCount,
        removed: applied.removedCount,
        updated: applied.updatedCount,
      );
      return applied;
    } on FridgeChangeException catch (e) {
      result = e.code.name;
      rethrow;
    } finally {
      session.log(
        'fridge.apply appUserId=$appUserId lines=${lines.length} '
        'added=${counts.added} deducted=${counts.deducted} '
        'removed=${counts.removed} updated=${counts.updated} result=$result',
      );
    }
  }

  Future<String> _foodName(Session session, UuidValue foodItemId) async {
    final food = await FoodItem.db.findById(session, foodItemId);
    return food?.name ?? 'Thực phẩm';
  }

  Future<AppUser> _requireCurrentAppUser(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authInfo.authUserId);
  }

  Future<void> _requireMembership(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    final isMember = await _familyGroups.isMember(
      session,
      familyGroupId,
      appUserId,
    );
    if (!isMember) {
      throw const ForbiddenException(
        'Bạn không phải là thành viên của nhóm gia đình này.',
      );
    }
  }
}
