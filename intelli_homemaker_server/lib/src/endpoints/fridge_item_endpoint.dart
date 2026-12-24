import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_change_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_item_service.dart';
import 'package:serverpod/serverpod.dart';

/// API quản lý thực phẩm trong tủ lạnh gia đình ([FridgeItem]).
///
/// Yêu cầu đăng nhập. Mọi thành viên trong nhóm gia đình đều có quyền xem, thêm,
/// sửa và xóa thực phẩm trong tủ lạnh của nhóm. Endpoint chỉ kiểm quyền rồi gọi
/// service; giao dịch thống kê và lời nhắc hạn nằm trong [FridgeItemService].
class FridgeItemEndpoint extends Endpoint {
  FridgeItemEndpoint({
    FamilyAccess? access,
    FridgeItemService? fridgeItems,
    FridgeChangeService? changes,
    FamilyGroupService? familyGroups,
  }) : _access = access ?? FamilyAccess(),
       _fridgeItems = fridgeItems ?? FridgeItemService(),
       _changes = changes ?? FridgeChangeService(),
       _familyGroups = familyGroups ?? FamilyGroupService();

  final FamilyAccess _access;
  final FridgeItemService _fridgeItems;
  final FridgeChangeService _changes;
  final FamilyGroupService _familyGroups;

  @override
  bool get requireLogin => true;

  /// Lấy danh sách thực phẩm trong tủ lạnh của nhóm gia đình [familyGroupId].
  Future<List<FridgeItem>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final caller = await _access.requireCaller(session);
    await _access.requireMember(session, familyGroupId, caller.id!);

    return _fridgeItems.listForFamily(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết thực phẩm trong tủ lạnh theo [id].
  Future<FridgeItem> getById(Session session, UuidValue id) async {
    final caller = await _access.requireCaller(session);
    final item = await _fridgeItems.requireById(session, id);
    await _access.requireMember(session, item.familyId, caller.id!);
    return item;
  }

  /// Thêm thực phẩm vào tủ lạnh.
  ///
  /// Nếu thực phẩm có hạn sử dụng (`expiry`), hệ thống sẽ tự động lên lịch thông báo
  /// nhắc hết hạn cho tất cả thành viên hiện tại trong nhóm gia đình.
  Future<FridgeItem> create(Session session, FridgeItem item) async {
    final caller = await _access.requireCaller(session);
    await _access.requireMember(session, item.familyId, caller.id!);
    return _fridgeItems.create(session, item);
  }

  /// Cập nhật thực phẩm trong tủ lạnh.
  /// Tự động đồng bộ lại lịch thông báo nhắc hết hạn nếu hạn sử dụng thay đổi.
  Future<FridgeItem> update(Session session, FridgeItem item) async {
    final caller = await _access.requireCaller(session);
    final familyId = await _fridgeItems.familyIdOf(session, item.id);
    await _access.requireMember(session, familyId, caller.id!);
    return _fridgeItems.update(session, item);
  }

  /// Xóa thực phẩm khỏi tủ lạnh theo [id].
  /// Tự động xóa thông báo nhắc hết hạn tương ứng.
  Future<bool> delete(Session session, UuidValue id) async {
    final caller = await _access.requireCaller(session);
    final familyId = await _fridgeItems.familyIdOf(session, id);
    await _access.requireMember(session, familyId, caller.id!);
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
      final caller = await _access.requireCaller(session);
      appUserId = caller.id!;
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
}
