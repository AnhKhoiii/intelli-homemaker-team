import 'task_assignee.dart';
import 'task_item.dart';

export 'task_tags.dart';

/// Lỗi nhập liệu của một công việc, widget tự đổi sang câu chữ.
enum TaskInputIssue { emptyTitle, invalidQuantity }

/// Kiểm tên rồi số lượng. Số lượng `null` là hợp lệ.
TaskInputIssue? findTaskInputIssue({required String title, double? quantity}) {
  if (title.trim().isEmpty) return TaskInputIssue.emptyTitle;
  if (quantity != null && (quantity <= 0 || !quantity.isFinite)) {
    return TaskInputIssue.invalidQuantity;
  }
  return null;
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
    switch (findTaskInputIssue(title: title, quantity: quantity)) {
      case TaskInputIssue.emptyTitle:
        throw ArgumentError('Task title must not be empty');
      case TaskInputIssue.invalidQuantity:
        throw ArgumentError('Quantity must be a positive finite number');
      case null:
        return;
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
