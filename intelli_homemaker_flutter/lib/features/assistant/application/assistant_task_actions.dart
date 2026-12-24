import '../../tasks/domain/task_assignee.dart';
import '../../tasks/domain/task_draft.dart';

/// Ghi công việc theo đề xuất của trợ lý sau khi người dùng xác nhận. Bản thật
/// là `AssistantTaskGateway` trong `lib/app/`.
abstract interface class AssistantTaskActions {
  Future<void> create(TaskDraft draft);

  /// Trường `null` thì giữ giá trị cũ.
  Future<void> update({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  });

  Future<void> delete(String taskId);

  /// Thành viên để chọn người thực hiện.
  Future<List<TaskAssignee>> loadAssignees();
}
