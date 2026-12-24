import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';

abstract interface class TaskRepository {
  Future<List<TaskItem>> getTasks(TaskScope scope);
  Future<List<TaskAssignee>> getAssignees();
  Future<TaskItem> addTask(TaskDraft draft);
  Future<TaskItem> updateTask(TaskItem task);
  Future<void> deleteTask(String taskId);
  Future<TaskItem> setTaskDone(String taskId, bool isDone);
}
