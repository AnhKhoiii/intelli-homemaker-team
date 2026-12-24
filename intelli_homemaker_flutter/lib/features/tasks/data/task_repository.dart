import '../domain/task_assignee.dart';
import '../domain/task_draft.dart';
import '../domain/task_item.dart';

abstract interface class TaskRepository {
  Future<List<TaskItem>> getTasks(TaskScope scope);
  Future<List<TaskAssignee>> getAssignees();
  Future<TaskItem> addTask(TaskDraft draft);

  /// Chỉ ghi đè mô tả khi [updateDescription] là `true` và `task.description`
  /// khác null. Mọi trường hợp khác giữ nguyên mô tả đang lưu.
  Future<TaskItem> updateTask(TaskItem task, {bool updateDescription = false});
  Future<void> deleteTask(String taskId);
  Future<TaskItem> setTaskDone(String taskId, bool isDone);
}
