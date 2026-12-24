import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Dịch vụ nội bộ quản lý các thông báo được lập lịch ([ScheduledNotifyInstance]).
///
/// Không expose endpoint trực tiếp ra client. Các thông báo được tạo bởi các service/endpoint
/// khác (như FamilyTask, FridgeItem) và sẽ được xử lý bởi cronjob/push notification sau này.
///
/// Thông báo có tính bất biến sau khi tạo (không hỗ trợ cập nhật).
class ScheduledNotifyInstanceService {
  static const int maxDescriptionLength = 500;

  /// Lấy danh sách thông báo theo người nhận ([targetAppUserId]).
  Future<List<ScheduledNotifyInstance>> listForTarget(
    Session session,
    int targetAppUserId, {
    int? limit,
    int? offset,
  }) {
    return ScheduledNotifyInstance.db.find(
      session,
      where: (t) => t.targetId.equals(targetAppUserId),
      include: ScheduledNotifyInstance.include(
        target: AppUser.include(),
      ),
      orderBy: (t) => t.scheduledAt,
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
  }

  /// Lấy chi tiết thông báo theo [id].
  Future<ScheduledNotifyInstance?> getById(Session session, UuidValue id) {
    return ScheduledNotifyInstance.db.findById(
      session,
      id,
      include: ScheduledNotifyInstance.include(
        target: AppUser.include(),
      ),
    );
  }

  /// Tạo một thông báo mới.
  Future<ScheduledNotifyInstance> create(
    Session session,
    ScheduledNotifyInstance instance, {
    Transaction? transaction,
  }) async {
    _validate(instance);
    return ScheduledNotifyInstance.db.insertRow(
      session,
      instance,
      transaction: transaction,
    );
  }

  /// Tạo danh sách thông báo theo lô (ví dụ cho toàn bộ thành viên gia đình).
  Future<List<ScheduledNotifyInstance>> createBatch(
    Session session,
    List<ScheduledNotifyInstance> instances,
  ) async {
    for (final instance in instances) {
      _validate(instance);
    }
    return ScheduledNotifyInstance.db.insert(session, instances);
  }

  /// Xóa thông báo theo [id].
  Future<bool> delete(
    Session session,
    UuidValue id, {
    Transaction? transaction,
  }) async {
    final existing = await ScheduledNotifyInstance.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (existing == null) {
      throw const NotFoundException('Thông báo không tồn tại.');
    }
    final deleted = await ScheduledNotifyInstance.db.deleteRow(
      session,
      existing,
      transaction: transaction,
    );
    return deleted.id != null;
  }

  void _validate(ScheduledNotifyInstance instance) {
    if (instance.scheduledAt == null) {
      throw const ValidationException(
        'Thời gian lên lịch không được để trống.',
      );
    }
    final desc = instance.description?.trim() ?? '';
    if (desc.length > maxDescriptionLength) {
      throw const ValidationException(
        'Mô tả thông báo tối đa $maxDescriptionLength ký tự.',
      );
    }
  }
}
