import 'task_assignee.dart';

enum TaskScope {
  personal,
  family,
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.scope,
    required this.isDone,
    this.description,
    this.quantity,
    this.unit,
    this.dueDate,
    this.assignee,
  });

  final String id;
  final String title;
  final TaskScope scope;
  final bool isDone;
  final String? description;
  final double? quantity;
  final String? unit;
  final DateTime? dueDate;
  final TaskAssignee? assignee;

  int? get daysUntilDue {
    if (dueDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.difference(today).inDays;
  }

  TaskItem copyWith({
    String? id,
    String? title,
    TaskScope? scope,
    bool? isDone,
    String? description,
    double? quantity,
    String? unit,
    DateTime? dueDate,
    TaskAssignee? assignee,
    bool clearDescription = false,
    bool clearAssignee = false,
    bool clearDueDate = false,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      scope: scope ?? this.scope,
      isDone: isDone ?? this.isDone,
      description: clearDescription ? null : (description ?? this.description),
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      assignee: clearAssignee ? null : (assignee ?? this.assignee),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
