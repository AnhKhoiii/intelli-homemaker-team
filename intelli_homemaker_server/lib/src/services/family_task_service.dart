import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/user_profile_lookup.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Nghiệp vụ quản lý công việc gia đình ([FamilyTask]).
///
/// Service chỉ bảo vệ các invariant của dữ liệu và truy vấn DB;
/// việc kiểm tra quyền truy cập thuộc về tầng Endpoint.
class FamilyTaskService {
  static const String personalTag = '[PERSONAL]';
  static const int maxNameLength = 150;
  static const int maxDescriptionLength = 1000;
  static const int maxItemsCount = 100;

  static bool isPersonalDescription(String? description) =>
      (description ?? '').contains(personalTag);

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

  /// Lấy chi tiết một công việc theo [taskId].
  Future<FamilyTask?> getById(Session session, UuidValue taskId) async {
    final row = await FamilyTask.db.findById(
      session,
      taskId,
      include: FamilyTask.include(
        assignedTo: AppUser.include(authUser: AuthUser.include()),
        createBy: AppUser.include(authUser: AuthUser.include()),
        familyGroup: FamilyGroup.include(),
      ),
    );
    if (row == null) return null;
    final enriched = await _attachAssigneeNames(session, [row]);
    return enriched.first;
  }

  /// Tạo một công việc mới.
  ///
  /// Gán [creatorAppUserId] làm người tạo (`createById`).
  Future<FamilyTask> create(
    Session session,
    FamilyTask task, {
    required int creatorAppUserId,
  }) async {
    final cleanName = _validateName(task.name);
    final cleanDescription = _validateDescription(task.description);
    _validateItems(task.items);

    final newTask = task.copyWith(
      name: cleanName,
      description: cleanDescription,
      createById: creatorAppUserId,
    );

    final created = await FamilyTask.db.insertRow(session, newTask);
    final enriched = await _attachAssigneeNames(session, [created]);
    return enriched.first;
  }

  /// Gắn lời nhắc [reminderId] vào công việc [task].
  Future<FamilyTask> linkReminder(
    Session session,
    FamilyTask task,
    UuidValue reminderId,
  ) async {
    await FamilyTask.db.updateRow(
      session,
      task.copyWith(scheduledNotifyInstanceId: reminderId),
      columns: (t) => [t.scheduledNotifyInstanceId],
    );
    return task.copyWith(scheduledNotifyInstanceId: reminderId);
  }

  /// Cập nhật thông tin công việc.
  ///
  /// Chỉ cập nhật: `name`, `description`, `items`, `dueDate`, `assignedToId`.
  Future<FamilyTask> update(Session session, FamilyTask task) async {
    if (task.id == null) {
      throw const ValidationException('ID công việc không được để trống.');
    }

    final existing = await FamilyTask.db.findById(session, task.id!);
    if (existing == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }

    final cleanName = _validateName(task.name);
    final cleanDescription = _validateDescription(task.description);
    _validateItems(task.items);

    final updated = existing.copyWith(
      name: cleanName,
      description: cleanDescription,
      items: task.items,
      dueDate: task.dueDate,
      assignedToId: task.assignedToId,
    );

    final saved = await FamilyTask.db.updateRow(
      session,
      updated,
      columns: (t) => [
        t.name,
        t.description,
        t.items,
        t.dueDate,
        t.assignedToId,
      ],
    );
    final enriched = await _attachAssigneeNames(session, [saved]);
    return enriched.first;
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

  /// Xóa công việc theo [taskId].
  ///
  /// Trả về `true` nếu xóa thành công.
  Future<bool> delete(Session session, UuidValue taskId) async {
    final existing = await FamilyTask.db.findById(session, taskId);
    if (existing == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }

    final deleted = await FamilyTask.db.deleteRow(session, existing);
    return deleted.id != null;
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

  void _validateItems(List<FoodItemInstance> items) {
    if (items.length > maxItemsCount) {
      throw const ValidationException(
        'Danh sách nguyên liệu/thực phẩm tối đa $maxItemsCount mục.',
      );
    }
  }
}
