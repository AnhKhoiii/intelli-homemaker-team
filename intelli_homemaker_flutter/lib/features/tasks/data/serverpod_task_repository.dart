import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';
import 'task_repository.dart';

/// Repository công việc gia đình và danh sách mua sắm kết nối Serverpod Endpoint ([FamilyTaskEndpoint]).
class ServerpodTaskRepository implements TaskRepository {
  ServerpodTaskRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  /// Thêm hoặc gỡ thẻ trạng thái ([taskDoneTag], [taskPersonalTag]) mà không phụ thuộc dấu cách thừa sau khi server trim.
  static String applyDescriptionTag(
    String description,
    String tag,
    bool present,
  ) {
    final cleaned = description
        .replaceAll(RegExp(RegExp.escape(tag), caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (!present) return cleaned;
    return cleaned.isEmpty ? tag : '$tag $cleaned';
  }

  @override
  Future<List<TaskItem>> getTasks(TaskScope scope) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    const pageSize = 100;
    final tasks = <protocol.FamilyTask>[];
    var offset = 0;
    while (true) {
      final batch = await _client.familyTask.listByFamily(
        familyId,
        limit: pageSize,
        offset: offset,
      );
      tasks.addAll(batch);
      if (batch.length < pageSize) break;
      offset += batch.length;
    }
    final mapped = tasks.map(mapProtocolTask).toList();

    if (scope == TaskScope.personal) {
      return mapped.where((t) => t.scope == TaskScope.personal).toList();
    }
    return mapped.where((t) => t.scope == TaskScope.family).toList();
  }

  @override
  Future<List<TaskAssignee>> getAssignees() async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    final members = await _client.familyGroup.listMembers(familyId);
    return members.map((m) {
      final id = m.appUserId.toString();
      final name = _resolveMemberName(
        displayName: m.displayName,
        userName: m.userName,
        appUserId: m.appUserId,
      );
      return TaskAssignee(
        id: id,
        name: name,
        avatarText: _initials(name),
      );
    }).toList();
  }

  @override
  Future<TaskItem> addTask(TaskDraft draft) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final normalized = draft.normalized();
    final members = await _client.familyGroup.listMembers(familyId);
    final resolvedAssigneeId = _resolveAssigneeId(
      members,
      normalized.assignee?.id,
    );

    var description = stripTaskControlTags(normalized.description ?? '');
    if (normalized.scope == TaskScope.personal) {
      description = applyDescriptionTag(description, taskPersonalTag, true);
    }
    description = truncateTaskText(description, maxTaskDescriptionLength);

    final items = [
      for (final item in normalized.items) _toFoodItemInstance(item),
    ];

    final task = protocol.FamilyTask(
      familyGroupId: familyId,
      name: normalized.title,
      description: description,
      items: items,
      assignedToId: resolvedAssigneeId,
      createById: resolvedAssigneeId,
      dueDate: normalized.dueDate,
    );

    final created = await _client.familyTask.create(task);
    return mapProtocolTask(created);
  }

  protocol.FoodItemInstance _toFoodItemInstance(TaskDraftItem item) {
    final unitId = item.measuringUnitId == null
        ? null
        : protocol.UuidValue.fromString(item.measuringUnitId!);
    return protocol.FoodItemInstance(
      foodItem: protocol.FoodItem(
        id: protocol.UuidValue.fromString(item.foodItemId),
        name: item.name,
      ),
      quantity: item.quantity,
      measuringUnit: unitId == null
          ? null
          : protocol.MeasuringUnit(
              id: unitId,
              name: item.unitName ?? '',
              // baseUnitId bắt buộc trong model sinh tự động nên gán bằng chính id đơn vị.
              baseUnitId: unitId,
              scaleFactor: 1,
            ),
    );
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) =>
      updateTaskDetails(task, updateDescription: false);

  /// Cập nhật công việc, cho phép ghi đè mô tả khi [updateDescription] là `true`.
  Future<TaskItem> updateTaskDetails(
    TaskItem task, {
    bool updateDescription = false,
  }) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final members = await _client.familyGroup.listMembers(familyId);
    final resolvedAssigneeId = _resolveAssigneeId(members, task.assignee?.id);
    final taskUuid = protocol.UuidValue.fromString(task.id);
    final existing = await _client.familyTask.getById(taskUuid);

    var description = updateDescription && task.description != null
        ? stripTaskControlTags(task.description!)
        : (existing.description ?? '');
    description = applyDescriptionTag(
      description,
      taskPersonalTag,
      task.scope == TaskScope.personal,
    );
    description = applyDescriptionTag(description, taskDoneTag, task.isDone);
    description = truncateTaskText(description, maxTaskDescriptionLength);

    final updated = protocol.FamilyTask(
      id: taskUuid,
      familyGroupId: familyId,
      name: task.title,
      description: description,
      items: existing.items,
      assignedToId: resolvedAssigneeId,
      createById: existing.createById,
      dueDate: task.dueDate,
      scheduledNotifyInstanceId: existing.scheduledNotifyInstanceId,
    );

    final result = await _client.familyTask.update(updated);
    return mapProtocolTask(result);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _client.familyTask.delete(protocol.UuidValue.fromString(taskId));
  }

  @override
  Future<TaskItem> setTaskDone(String taskId, bool isDone) async {
    final task = await _client.familyTask.getById(
      protocol.UuidValue.fromString(taskId),
    );

    final description = truncateTaskText(
      applyDescriptionTag(task.description ?? '', taskDoneTag, isDone),
      maxTaskDescriptionLength,
    );

    final updated = task.copyWith(description: description);
    final result = await _client.familyTask.update(updated);
    return mapProtocolTask(result);
  }

  /// Ánh xạ bản ghi Serverpod [protocol.FamilyTask] sang domain [TaskItem].
  @visibleForTesting
  TaskItem mapProtocolTask(protocol.FamilyTask task) {
    final description = task.description ?? '';
    final isDone = description.contains(taskDoneTag);
    final isPersonal = description.contains(taskPersonalTag);
    final cleanedDescription = stripTaskControlTags(description);
    final title = task.name ?? 'Công việc';

    TaskAssignee? assignee;
    if (task.assignedToId > 0) {
      final name = _resolveMemberName(
        displayName: task.assignedToName,
        appUserId: task.assignedToId,
      );
      assignee = TaskAssignee(
        id: task.assignedToId.toString(),
        name: name,
        avatarText: _initials(name),
      );
    }

    return TaskItem(
      id: task.id!.uuid,
      title: title,
      scope: isPersonal ? TaskScope.personal : TaskScope.family,
      isDone: isDone,
      description: cleanedDescription.isEmpty ? null : cleanedDescription,
      // Server trả UTC, còn giao diện đọc ngày, tháng, năm theo giờ máy.
      dueDate: task.dueDate?.toLocal(),
      assignee: assignee,
    );
  }

  int _resolveAssigneeId(
    List<protocol.FamilyGroupAppUser> members,
    String? assigneeId,
  ) {
    if (members.isEmpty) {
      throw StateError('Nhóm gia đình chưa có thành viên.');
    }
    final parsed = assigneeId == null ? null : int.tryParse(assigneeId);
    if (parsed != null && members.any((m) => m.appUserId == parsed)) {
      return parsed;
    }
    return members.first.appUserId;
  }

  String _resolveMemberName({
    String? displayName,
    String? userName,
    required int appUserId,
  }) {
    final trimmed = displayName?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    final trimmedUser = userName?.trim();
    if (trimmedUser != null && trimmedUser.isNotEmpty) return trimmedUser;
    return 'Thành viên #$appUserId';
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'TV';
    if (parts.length == 1) {
      final single = parts.first;
      return (single.length >= 2 ? single.substring(0, 2) : single)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
