// Tệp: task_models.dart

class Assignee {
  final String id;
  final String name;
  final String avatarText; // Chữ cái đầu (VD: MC, LC)

  Assignee({required this.id, required this.name, required this.avatarText});
}

class TaskItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final DateTime dueDate;
  final Assignee assignee;
  final bool isDone;
  final String scope; // 'family' hoặc 'personal'

  TaskItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.dueDate,
    required this.assignee,
    required this.isDone,
    required this.scope,
  });

  // Hàm tính số ngày còn lại để xác định task có bị quá hạn (Late) không
  int get daysUntilDue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }
}
