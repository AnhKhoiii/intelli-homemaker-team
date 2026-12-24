import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';

/// Ánh xạ bản ghi Serverpod [protocol.FamilyTask] sang domain [TaskItem].
TaskItem taskItemFromProtocol(protocol.FamilyTask task) {
  final description = task.description ?? '';
  final isDone = description.contains(taskDoneTag);
  final isPersonal = description.contains(taskPersonalTag);
  final cleanedDescription = stripTaskControlTags(description);
  final title = task.name ?? 'Công việc';

  TaskAssignee? assignee;
  if (task.assignedToId > 0) {
    final name = _memberName(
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
    quantity: task.quantity,
    unit: task.unitName,
    dueDate: task.dueDate?.toLocal(),
    assignee: assignee,
  );
}

/// Ánh xạ thành viên nhóm sang người được giao việc.
TaskAssignee taskAssigneeFromMember(protocol.FamilyGroupAppUser member) {
  final name = _memberName(
    displayName: member.displayName,
    userName: member.userName,
    appUserId: member.appUserId,
  );
  return TaskAssignee(
    id: member.appUserId.toString(),
    name: name,
    avatarText: _initials(name),
  );
}

/// Đổi một mục nháp sang [protocol.FoodItemInstance].
protocol.FoodItemInstance foodItemInstanceFromDraft(TaskDraftItem item) {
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

String _memberName({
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
    return (single.length >= 2 ? single.substring(0, 2) : single).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
