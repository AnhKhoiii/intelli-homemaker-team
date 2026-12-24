import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';
import 'task_repository.dart';

class MockTaskRepository implements TaskRepository {
  MockTaskRepository({
    List<TaskItem>? initialTasks,
    List<TaskAssignee>? initialAssignees,
  }) {
    _assignees =
        initialAssignees ??
        [
          const TaskAssignee(
            id: 'assignee_1',
            name: 'Minh Châu',
            avatarText: 'MC',
          ),
          const TaskAssignee(
            id: 'assignee_2',
            name: 'Lan Chi',
            avatarText: 'LC',
          ),
          const TaskAssignee(
            id: 'assignee_3',
            name: 'Hoàng Nam',
            avatarText: 'HN',
          ),
        ];

    _tasks =
        initialTasks ??
        [
          // Personal tasks
          TaskItem(
            id: 'task_p1',
            title: 'Mua sữa tươi không đường',
            scope: TaskScope.personal,
            isDone: false,
            quantity: 2,
            unit: 'hộp',
            dueDate: DateTime.now().add(const Duration(days: 1)),
          ),
          TaskItem(
            id: 'task_p2',
            title: 'Mua bánh mì nguyên cám',
            scope: TaskScope.personal,
            isDone: false,
            quantity: 1,
            unit: 'ổ',
            dueDate: DateTime.now(),
          ),
          TaskItem(
            id: 'task_p3',
            title: 'Mua cà phê hạt',
            scope: TaskScope.personal,
            isDone: true,
            quantity: 500,
            unit: 'g',
            dueDate: DateTime.now().subtract(const Duration(days: 1)),
          ),
          // Family tasks
          TaskItem(
            id: 'task_f1',
            title: 'Mua hạt nêm và nước mắm',
            scope: TaskScope.family,
            isDone: false,
            quantity: 1,
            unit: 'gói',
            dueDate: DateTime.now(),
            assignee: _assignees[0],
          ),
          TaskItem(
            id: 'task_f2',
            title: 'Dọn dẹp kệ đựng đồ khô',
            scope: TaskScope.family,
            isDone: false,
            dueDate: DateTime.now().add(const Duration(days: 2)),
            assignee: _assignees[1],
          ),
          TaskItem(
            id: 'task_f3',
            title: 'Mua nước rửa chén',
            scope: TaskScope.family,
            isDone: true,
            quantity: 1,
            unit: 'chai',
            dueDate: DateTime.now().subtract(const Duration(days: 1)),
            assignee: _assignees[0],
          ),
        ];
  }

  late final List<TaskAssignee> _assignees;
  late final List<TaskItem> _tasks;
  int _counter = 100;

  @override
  Future<List<TaskItem>> getTasks(TaskScope scope) async {
    return _tasks.where((task) => task.scope == scope).toList();
  }

  @override
  Future<List<TaskAssignee>> getAssignees() async {
    return List.unmodifiable(_assignees);
  }

  @override
  Future<TaskItem> addTask(TaskDraft draft) async {
    final normalized = draft.normalized();
    final cleaned = stripTaskControlTags(normalized.description ?? '');
    final maxBody = normalized.scope == TaskScope.personal
        ? maxTaskDescriptionLength - taskPersonalTag.length - 1
        : maxTaskDescriptionLength;
    final description = cleaned.isEmpty
        ? null
        : truncateTaskText(cleaned, maxBody);
    final newTask = TaskItem(
      id: 'task_${_counter++}',
      title: normalized.title,
      scope: normalized.scope,
      isDone: false,
      description: description,
      quantity: normalized.quantity,
      unit: normalized.unit,
      dueDate: normalized.dueDate,
      assignee: normalized.assignee,
    );
    _tasks.add(newTask);
    return newTask;
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) =>
      updateTaskDetails(task, updateDescription: false);

  /// Cập nhật công việc, cho phép ghi đè mô tả khi [updateDescription] là `true`.
  Future<TaskItem> updateTaskDetails(
    TaskItem task, {
    bool updateDescription = false,
  }) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) {
      throw StateError('Task with id ${task.id} not found');
    }
    final existing = _tasks[index];
    final nextDescription = updateDescription && task.description != null
        ? truncateTaskText(
            stripTaskControlTags(task.description!),
            maxTaskDescriptionLength,
          )
        : existing.description;
    final updated = task.copyWith(
      description: nextDescription,
      clearDescription: nextDescription == null || nextDescription.isEmpty,
    );
    _tasks[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) {
      throw StateError('Task with id $taskId not found');
    }
    _tasks.removeAt(index);
  }

  @override
  Future<TaskItem> setTaskDone(String taskId, bool isDone) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) {
      throw StateError('Task with id $taskId not found');
    }
    final updated = _tasks[index].copyWith(isDone: isDone);
    _tasks[index] = updated;
    return updated;
  }
}
