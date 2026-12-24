import 'dart:async';

import '../features/assistant/application/assistant_task_actions.dart';
import '../features/tasks/application/tasks_controller.dart';
import '../features/tasks/data/task_repository.dart';
import '../features/tasks/domain/task_assignee.dart';
import '../features/tasks/domain/task_draft.dart';
import '../features/tasks/domain/task_item.dart';

/// Luật ghi công việc khi người dùng xác nhận một đề xuất của trợ lý.
class AssistantTaskGateway implements AssistantTaskActions {
  AssistantTaskGateway({
    required this.tasks,
    required this.repository,
    required this.isActive,
    required this.onChanged,
  });

  final TasksController tasks;
  final TaskRepository repository;

  /// `AppShell` còn sống. Không tải lại màn chính sau khi nó đã đóng.
  final bool Function() isActive;

  /// Tải lại màn chính sau khi đã ghi và tải lại danh sách công việc.
  final void Function() onChanged;

  @override
  Future<void> create(TaskDraft draft) async {
    await tasks.addTask(draft);
    await _refresh();
  }

  @override
  Future<void> update({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) async {
    final existing = await _find(taskId);
    if (existing == null) {
      throw StateError('Không tìm thấy công việc.');
    }
    final updated = existing.copyWith(
      title: title ?? existing.title,
      description: description ?? existing.description,
      dueDate: dueDate ?? existing.dueDate,
      isDone: isCompleted ?? existing.isDone,
    );
    await tasks.updateTask(updated, updateDescription: description != null);
    await _refresh();
  }

  @override
  Future<void> delete(String taskId) async {
    await tasks.deleteTask(taskId);
    await _refresh();
  }

  @override
  Future<List<TaskAssignee>> loadAssignees() async {
    if (tasks.assignees.isNotEmpty) return tasks.assignees;
    return repository.getAssignees();
  }

  /// Tìm theo thứ tự: danh sách đang có, việc gia đình, rồi việc cá nhân.
  Future<TaskItem?> _find(String taskId) async {
    for (final task in tasks.tasks) {
      if (task.id == taskId) return task;
    }
    for (final scope in [TaskScope.family, TaskScope.personal]) {
      for (final task in await repository.getTasks(scope)) {
        if (task.id == taskId) return task;
      }
    }
    return null;
  }

  Future<void> _refresh() async {
    if (isActive()) await tasks.load();
    if (isActive()) onChanged();
  }
}
