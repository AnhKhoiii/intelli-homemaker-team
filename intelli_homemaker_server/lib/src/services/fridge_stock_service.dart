import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:uuid/uuid.dart' as uuid;

/// Phần đi kèm mọi lần đổi tủ: giao dịch cho thống kê và nhắc hạn.
///
/// Dùng chung cho màn Tủ lạnh và đường ghi từ chat, để hai đường không lệch
/// nhau. Mọi hàm nhận [Transaction] tùy chọn.
class FridgeStockService {
  static const Duration remindBefore = Duration(days: 3);

  /// Thay đổi gần bằng 0 thì không ghi.
  Future<void> logTransaction(
    Session session, {
    required UuidValue familyId,
    required UuidValue foodItemId,
    required UuidValue measuringUnitId,
    required double quantityChange,
    Transaction? transaction,
  }) async {
    if (quantityChange.abs() < 1e-9) return;
    await FridgeTransaction.db.insertRow(
      session,
      FridgeTransaction(
        familyId: familyId,
        foodItemId: foodItemId,
        measuringUnitId: measuringUnitId,
        quantityChange: quantityChange,
        createdAt: DateTime.now(),
      ),
      transaction: transaction,
    );
  }

  /// Nhắc mọi thành viên hiện tại 3 ngày trước hạn; hạn đã sát thì nhắc ngay.
  Future<void> scheduleExpiryReminders(
    Session session, {
    required UuidValue familyId,
    required UuidValue itemId,
    required String foodName,
    required DateTime expiry,
    Transaction? transaction,
  }) async {
    final memberIds = await _memberIds(session, familyId, transaction);
    if (memberIds.isEmpty) return;

    final now = DateTime.now();
    final remindAt = expiry.subtract(remindBefore);
    final scheduledAt = remindAt.isBefore(now) ? now : remindAt;

    await ScheduledNotifyInstance.db.insert(
      session,
      [
        for (final memberId in memberIds)
          ScheduledNotifyInstance(
            id: reminderId(itemId, memberId),
            description: 'Thực phẩm sắp hết hạn: $foodName',
            targetId: memberId,
            scheduledAt: scheduledAt,
          ),
      ],
      transaction: transaction,
    );
  }

  Future<void> deleteExpiryReminders(
    Session session, {
    required UuidValue familyId,
    required UuidValue itemId,
    Transaction? transaction,
  }) async {
    final memberIds = await _memberIds(session, familyId, transaction);
    if (memberIds.isEmpty) return;

    final ids = {for (final id in memberIds) reminderId(itemId, id)};
    await ScheduledNotifyInstance.db.deleteWhere(
      session,
      where: (t) => t.id.inSet(ids),
      transaction: transaction,
    );
  }

  /// Id nhắc hạn suy ra từ dòng tủ và người nhận, để xóa lại được.
  static UuidValue reminderId(UuidValue itemId, int memberId) =>
      UuidValue.fromString(
        const uuid.Uuid().v5(
          uuid.Namespace.url.value,
          'fridge-reminder:${itemId.uuid}:$memberId',
        ),
      );

  Future<Set<int>> _memberIds(
    Session session,
    UuidValue familyId,
    Transaction? transaction,
  ) async {
    final rows = await FamilyGroupAppUser.db.find(
      session,
      where: (t) => t.familyGroupId.equals(familyId),
      transaction: transaction,
    );
    return {for (final row in rows) row.appUserId};
  }
}
