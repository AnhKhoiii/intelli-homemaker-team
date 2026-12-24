import 'task_assignee.dart';
import 'task_item.dart';

const int maxTaskDescriptionLength = 1000;
const String taskDoneTag = '[DONE]';
const String taskPersonalTag = '[PERSONAL]';

final RegExp _taskControlTagPattern = RegExp(
  r'\[(personal|done)\]',
  caseSensitive: false,
);

/// Gỡ các thẻ điều khiển `[PERSONAL]`/`[DONE]` (không phân biệt hoa thường) và gom khoảng trắng.
String stripTaskControlTags(String value) => value
    .replaceAll(_taskControlTagPattern, '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Cắt ngắn chuỗi theo giới hạn ký tự UTF-16 mà không tách đôi cặp surrogate.
String truncateTaskText(String value, int maxLength) {
  final trimmed = value.trim();
  if (trimmed.length <= maxLength) return trimmed;
  var end = maxLength - 1;
  if (end > 0 && (trimmed.codeUnitAt(end - 1) & 0xFC00) == 0xD800) end--;
  return '${trimmed.substring(0, end).trimRight()}…';
}

class TaskDraftItem {
  const TaskDraftItem({
    required this.foodItemId,
    required this.name,
    this.quantity = 0,
    this.measuringUnitId,
    this.unitName,
  });

  final String foodItemId;
  final String name;
  final double quantity;
  final String? measuringUnitId;
  final String? unitName;
}

class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.scope,
    this.quantity,
    this.unit,
    this.dueDate,
    this.assignee,
    this.description,
    this.items = const [],
  });

  final String title;
  final TaskScope scope;
  final double? quantity;
  final String? unit;
  final DateTime? dueDate;
  final TaskAssignee? assignee;
  final String? description;
  final List<TaskDraftItem> items;

  void validate() {
    if (title.trim().isEmpty) {
      throw ArgumentError('Task title must not be empty');
    }
    if (quantity != null && (quantity! <= 0 || !quantity!.isFinite)) {
      throw ArgumentError('Quantity must be a positive finite number');
    }
  }

  TaskDraft normalized() {
    validate();
    final trimmedDescription = description?.trim();
    return TaskDraft(
      title: title.trim(),
      scope: scope,
      quantity: quantity,
      unit: (unit == null || unit!.trim().isEmpty) ? null : unit!.trim(),
      dueDate: dueDate,
      assignee: scope == TaskScope.personal ? null : assignee,
      description: (trimmedDescription == null || trimmedDescription.isEmpty)
          ? null
          : trimmedDescription,
      items: List.unmodifiable(items),
    );
  }
}
