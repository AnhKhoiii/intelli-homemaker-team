import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';
import 'family_task_mapper.dart';
import 'task_repository.dart';

/// Repository công việc gia đình và danh sách mua sắm kết nối Serverpod Endpoint ([FamilyTaskEndpoint]).
class ServerpodTaskRepository implements TaskRepository {
  ServerpodTaskRepository({
    required this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client;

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
    final mapped = tasks.map(taskItemFromProtocol).toList();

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
    return members.map(taskAssigneeFromMember).toList();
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
      description = applyTaskTag(description, taskPersonalTag, true);
    }
    description = truncateTaskText(description, maxTaskDescriptionLength);

    final items = [
      for (final item in normalized.items) foodItemInstanceFromDraft(item),
    ];

    final task = protocol.FamilyTask(
      familyGroupId: familyId,
      name: normalized.title,
      description: description,
      items: items,
      quantity: normalized.quantity,
      unitName: normalized.unit,
      assignedToId: resolvedAssigneeId,
      createById: resolvedAssigneeId,
      dueDate: normalized.dueDate,
    );

    final created = await _client.familyTask.create(task);
    return taskItemFromProtocol(created);
  }

  @override
  Future<TaskItem> updateTask(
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
    description = applyTaskTag(
      description,
      taskPersonalTag,
      task.scope == TaskScope.personal,
    );
    description = applyTaskTag(description, taskDoneTag, task.isDone);
    description = truncateTaskText(description, maxTaskDescriptionLength);

    final updated = protocol.FamilyTask(
      id: taskUuid,
      familyGroupId: familyId,
      name: task.title,
      description: description,
      items: existing.items,
      quantity: task.quantity,
      unitName: task.unit,
      assignedToId: resolvedAssigneeId,
      createById: existing.createById,
      dueDate: task.dueDate,
      scheduledNotifyInstanceId: existing.scheduledNotifyInstanceId,
    );

    final result = await _client.familyTask.update(updated);
    return taskItemFromProtocol(result);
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
      applyTaskTag(task.description ?? '', taskDoneTag, isDone),
      maxTaskDescriptionLength,
    );

    final updated = task.copyWith(description: description);
    final result = await _client.familyTask.update(updated);
    return taskItemFromProtocol(result);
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
}
