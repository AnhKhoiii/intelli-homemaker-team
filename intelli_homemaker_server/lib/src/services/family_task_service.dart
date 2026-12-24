import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/user_profile_lookup.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/scheduled_notify_instance_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Nghiệp vụ quản lý công việc gia đình ([FamilyTask]).
///
/// Service giữ mọi luật của công việc (việc cá nhân, người được giao, lời nhắc,
/// độ dài) và truy vấn DB. Nó nhận mã người gọi qua tham số, không đọc session.
/// Việc kiểm người gọi có thuộc gia đình hay không là của `FamilyAccess`.
class FamilyTaskService {
  FamilyTaskService({
    FamilyGroupService? familyGroups,
    ScheduledNotifyInstanceService? notifications,
  }) : _familyGroups = familyGroups ?? FamilyGroupService(),
       _notifications = notifications ?? ScheduledNotifyInstanceService();

  final FamilyGroupService _familyGroups;
  final ScheduledNotifyInstanceService _notifications;

  static const String personalTag = '[PERSONAL]';
  static const int maxNameLength = 150;
  static const int maxDescriptionLength = 1000;
  static const int maxItemsCount = 100;
  static const int maxUnitNameLength = 50;

  static bool isPersonalDescription(String? description) =>
      (description ?? '').contains(personalTag);

  /// Trả mã gia đình sở hữu công việc [taskId], chỉ đọc dòng công việc.
  Future<UuidValue> familyIdOf(Session session, UuidValue? taskId) async {
    if (taskId == null) {
      throw const ValidationException('ID công việc không được để trống.');
    }
    final row = await FamilyTask.db.findById(session, taskId);
    if (row == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }
    return row.familyGroupId;
  }

  /// Lấy danh sách công việc của nhóm gia đình có ID [familyGroupId].
  /// Khi truyền [viewerAppUserId], công việc cá nhân (`[PERSONAL]`) của thành viên khác bị ẩn.
  Future<List<FamilyTask>> listForFamily(
    Session session,
    UuidValue familyGroupId, {
    int? viewerAppUserId,
    int? limit,
    int? offset,
  }) async {
    final rows = await FamilyTask.db.find(
      session,
      where: (t) {
        var expr = t.familyGroupId.equals(familyGroupId);
        if (viewerAppUserId != null) {
          final isNotPersonal =
              t.description.equals(null) |
              (~t.description.like('%[PERSONAL]%'));
          expr = expr & (isNotPersonal | t.createById.equals(viewerAppUserId));
        }
        return expr;
      },
      include: FamilyTask.include(
        assignedTo: AppUser.include(authUser: AuthUser.include()),
        createBy: AppUser.include(authUser: AuthUser.include()),
      ),
      orderBy: (t) => t.dueDate,
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return _attachAssigneeNames(session, rows);
  }

  /// Lấy chi tiết công việc [taskId] cho [callerAppUserId].
  ///
  /// Việc cá nhân chỉ người tạo xem được.
  Future<FamilyTask> getById(
    Session session,
    UuidValue taskId, {
    required int callerAppUserId,
  }) async {
    final row = await FamilyTask.db.findById(
      session,
      taskId,
      include: FamilyTask.include(
        assignedTo: AppUser.include(authUser: AuthUser.include()),
        createBy: AppUser.include(authUser: AuthUser.include()),
        familyGroup: FamilyGroup.include(),
      ),
    );
    if (row == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }
    _requirePersonalOwner(row, callerAppUserId);
    final enriched = await _attachAssigneeNames(session, [row]);
    return enriched.first;
  }

  /// Tạo một công việc mới do [creatorAppUserId] gọi.
  ///
  /// Server bỏ qua `scheduledNotifyInstanceId` và `createById` client gửi.
  /// Có hạn chót thì tạo lời nhắc và gắn vào công việc.
  Future<FamilyTask> create(
    Session session,
    FamilyTask task, {
    required int creatorAppUserId,
  }) async {
    final isPersonal = isPersonalDescription(task.description);
    final input = task.copyWith(
      scheduledNotifyInstanceId: null,
      assignedToId: isPersonal ? creatorAppUserId : task.assignedToId,
    );
    if (!isPersonal) {
      await _requireAssigneeMember(
        session,
        input.familyGroupId,
        input.assignedToId,
      );
    }

    final cleanName = _validateName(input.name);
    final cleanDescription = _validateDescription(input.description);
    _validateItems(input.items);

    final cleanQuantity = _validateQuantity(input.quantity);
    final cleanUnit = _validateUnitName(input.unitName);

    // Công việc và lời nhắc cùng thành công hoặc cùng không.
    return session.db.transaction((transaction) async {
      final saved = await FamilyTask.db.insertRow(
        session,
        input.copyWith(
          name: cleanName,
          description: cleanDescription,
          quantity: cleanQuantity,
          unitName: cleanUnit,
          createById: creatorAppUserId,
        ),
        transaction: transaction,
      );
      final enriched = (await _attachAssigneeNames(session, [saved])).first;
      final dueDate = input.dueDate;
      if (dueDate == null) return enriched;
      final reminderId = await _createReminder(
        session,
        enriched,
        dueDate,
        transaction,
      );
      return enriched.copyWith(scheduledNotifyInstanceId: reminderId);
    });
  }

  /// Cập nhật công việc do [callerAppUserId] gọi.
  ///
  /// Chỉ cập nhật: `name`, `description`, `items`, `dueDate`, `assignedToId`.
  Future<FamilyTask> update(
    Session session,
    FamilyTask task, {
    required int callerAppUserId,
  }) async {
    final taskId = task.id;
    if (taskId == null) {
      throw const ValidationException('ID công việc không được để trống.');
    }
    final existing = await FamilyTask.db.findById(session, taskId);
    if (existing == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }
    _requirePersonalOwner(existing, callerAppUserId);

    final isPersonal = isPersonalDescription(task.description);
    // Việc cá nhân chỉ người tạo xem được, nên người khác chuyển việc gia đình
    // thành cá nhân sẽ tự mất quyền xem việc đó.
    if (isPersonal &&
        !isPersonalDescription(existing.description) &&
        existing.createById != callerAppUserId) {
      throw const ForbiddenException(
        'Chỉ người tạo mới chuyển được công việc gia đình thành cá nhân.',
      );
    }
    final assigneeId = isPersonal ? callerAppUserId : task.assignedToId;
    if (!isPersonal && assigneeId != existing.assignedToId) {
      await _requireAssigneeMember(
        session,
        existing.familyGroupId,
        assigneeId,
      );
    }

    final cleanName = _validateName(task.name);
    final cleanDescription = _validateDescription(task.description);
    _validateItems(task.items);

    final cleanQuantity = _validateQuantity(task.quantity);
    final cleanUnit = _validateUnitName(task.unitName);

    return session.db.transaction((transaction) async {
      var saved = await FamilyTask.db.updateRow(
        session,
        existing.copyWith(
          name: cleanName,
          description: cleanDescription,
          items: task.items,
          quantity: cleanQuantity,
          unitName: cleanUnit,
          dueDate: task.dueDate,
          assignedToId: assigneeId,
        ),
        columns: (t) => [
          t.name,
          t.description,
          t.items,
          t.quantity,
          t.unitName,
          t.dueDate,
          t.assignedToId,
        ],
        transaction: transaction,
      );
      saved = await _syncReminder(session, existing, saved, transaction);
      final enriched = await _attachAssigneeNames(session, [saved]);
      return enriched.first;
    });
  }

  /// Xóa công việc [taskId] do [callerAppUserId] gọi. Trả `true` nếu đã xóa.
  Future<bool> delete(
    Session session,
    UuidValue taskId, {
    required int callerAppUserId,
  }) async {
    final existing = await FamilyTask.db.findById(session, taskId);
    if (existing == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }
    _requirePersonalOwner(existing, callerAppUserId);

    return session.db.transaction((transaction) async {
      final deleted = await FamilyTask.db.deleteRow(
        session,
        existing,
        transaction: transaction,
      );
      final reminderId = existing.scheduledNotifyInstanceId;
      if (reminderId != null) {
        await _notifications.delete(
          session,
          reminderId,
          transaction: transaction,
        );
      }
      return deleted.id != null;
    });
  }

  /// Tạo lời nhắc cho [task] và gắn vào công việc, trả mã lời nhắc.
  Future<UuidValue> _createReminder(
    Session session,
    FamilyTask task,
    DateTime dueDate,
    Transaction transaction,
  ) async {
    final reminder = await _notifications.create(
      session,
      ScheduledNotifyInstance(
        description: 'Nhắc việc: ${task.name}',
        targetId: task.assignedToId,
        scheduledAt: dueDate,
      ),
      transaction: transaction,
    );
    await FamilyTask.db.updateRow(
      session,
      task.copyWith(scheduledNotifyInstanceId: reminder.id!),
      columns: (t) => [t.scheduledNotifyInstanceId],
      transaction: transaction,
    );
    return reminder.id!;
  }

  /// Đưa lời nhắc về khớp với công việc sau khi sửa.
  ///
  /// Hết hạn thì bỏ lời nhắc. Đổi hạn, người được giao hoặc tên thì thay lời
  /// nhắc cũ bằng lời nhắc mới. Không đổi gì thì giữ nguyên.
  Future<FamilyTask> _syncReminder(
    Session session,
    FamilyTask before,
    FamilyTask after,
    Transaction transaction,
  ) async {
    final oldId = before.scheduledNotifyInstanceId;
    final dueDate = after.dueDate;
    final unchanged =
        oldId != null &&
        dueDate != null &&
        before.dueDate == dueDate &&
        before.assignedToId == after.assignedToId &&
        before.name == after.name;
    if (unchanged) return after;
    if (oldId == null && dueDate == null) return after;

    var result = after;
    if (oldId != null) {
      result = after.copyWith(scheduledNotifyInstanceId: null);
      await FamilyTask.db.updateRow(
        session,
        result,
        columns: (t) => [t.scheduledNotifyInstanceId],
        transaction: transaction,
      );
      await _notifications.delete(session, oldId, transaction: transaction);
    }
    if (dueDate == null) return result;
    final newId = await _createReminder(session, result, dueDate, transaction);
    return result.copyWith(scheduledNotifyInstanceId: newId);
  }

  void _requirePersonalOwner(FamilyTask task, int callerAppUserId) {
    if (isPersonalDescription(task.description) &&
        task.createById != callerAppUserId) {
      throw const ForbiddenException(
        'Bạn không có quyền truy cập công việc cá nhân của người khác.',
      );
    }
  }

  Future<void> _requireAssigneeMember(
    Session session,
    UuidValue familyGroupId,
    int assigneeId,
  ) async {
    final isMember = await _familyGroups.isMember(
      session,
      familyGroupId,
      assigneeId,
    );
    if (!isMember) {
      throw const ValidationException(
        'Người được giao việc phải là thành viên trong nhóm gia đình.',
      );
    }
  }

  Future<List<FamilyTask>> _attachAssigneeNames(
    Session session,
    List<FamilyTask> tasks,
  ) async {
    final assigneeIds = tasks
        .map((t) => t.assignedToId)
        .where((id) => id > 0)
        .toSet();
    if (assigneeIds.isEmpty) return tasks;
    final infoByUser = await UserProfileLookupHelper.resolveByAppUserIds(
      session,
      assigneeIds,
    );
    return [
      for (final task in tasks)
        task.copyWith(
          assignedToName: infoByUser[task.assignedToId]?.displayName,
        ),
    ];
  }

  String _validateName(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) {
      throw const ValidationException('Tên công việc không được để trống.');
    }
    if (trimmed.length > maxNameLength) {
      throw const ValidationException(
        'Tên công việc tối đa $maxNameLength ký tự.',
      );
    }
    return trimmed;
  }

  String _validateDescription(String? description) {
    final trimmed = description?.trim() ?? '';
    if (trimmed.length > maxDescriptionLength) {
      throw const ValidationException(
        'Mô tả công việc tối đa $maxDescriptionLength ký tự.',
      );
    }
    return trimmed;
  }

  double? _validateQuantity(double? quantity) {
    if (quantity == null) return null;
    if (!quantity.isFinite || quantity <= 0) {
      throw const ValidationException('Số lượng phải là số dương.');
    }
    return quantity;
  }

  String? _validateUnitName(String? unitName) {
    final trimmed = unitName?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxUnitNameLength) {
      throw const ValidationException(
        'Đơn vị tối đa $maxUnitNameLength ký tự.',
      );
    }
    return trimmed;
  }

  void _validateItems(List<FoodItemInstance> items) {
    if (items.length > maxItemsCount) {
      throw const ValidationException(
        'Danh sách nguyên liệu/thực phẩm tối đa $maxItemsCount mục.',
      );
    }
  }
}
