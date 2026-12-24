import 'package:flutter/material.dart';
import '../../../shared/theme/app_colors.dart';
import '../application/tasks_controller.dart';
import '../domain/task_item.dart';
import 'widgets/task_delete_dialog.dart';
import 'widgets/task_form.dart';
import 'widgets/task_section.dart';
import 'widgets/task_switch.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.controller});

  final TasksController controller;

  void _openAddTask(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => TaskForm(
        currentScope: controller.selectedScope,
        availableAssignees: controller.assignees,
        onClose: () => Navigator.pop(bottomSheetContext),
        onSave: (draft) async {
          await controller.addTask(draft);
          if (bottomSheetContext.mounted) {
            Navigator.pop(bottomSheetContext);
          }
        },
      ),
    );
  }

  void _openEditTask(BuildContext context, TaskItem task) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => TaskForm(
        initialTask: task,
        currentScope: controller.selectedScope,
        availableAssignees: controller.assignees,
        onClose: () => Navigator.pop(bottomSheetContext),
        onSave: (draft) async {
          final updated = task.copyWith(
            title: draft.title,
            quantity: draft.quantity,
            unit: draft.unit,
            dueDate: draft.dueDate,
            assignee: draft.assignee,
            clearAssignee: draft.assignee == null,
            clearDueDate: draft.dueDate == null,
          );
          await controller.updateTask(updated);
          if (bottomSheetContext.mounted) {
            Navigator.pop(bottomSheetContext);
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, TaskItem task) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => TaskDeleteDialog(
        taskTitle: task.title,
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          try {
            await controller.deleteTask(task.id);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Không thể xóa công việc: $e')),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _toggleTask(BuildContext context, TaskItem task) async {
    try {
      await controller.toggleTask(task.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể đổi trạng thái công việc: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isLoading = controller.isLoading && controller.tasks.isEmpty;
        final hasError =
            controller.errorMessage != null && controller.tasks.isEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Công việc'),
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'tasks_add_fab',
            onPressed: () => _openAddTask(context),
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            tooltip: 'Thêm công việc',
            child: const Icon(Icons.add),
          ),
          body: SafeArea(
            child: hasError
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: controller.retry,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  )
                : isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: controller.retry,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      children: [
                        TaskSwitch(
                          currentScope: controller.selectedScope,
                          onScopeChanged: controller.setScope,
                        ),
                        const SizedBox(height: 20),
                        TaskSection(
                          sectionTitle: 'Cần làm',
                          tasks: controller.toBuyTasks,
                          onToggleTask: (task) => _toggleTask(context, task),
                          onEditTask: (task) => _openEditTask(context, task),
                          onDeleteTask: (task) => _confirmDelete(context, task),
                        ),
                        TaskSection(
                          sectionTitle: 'Đã hoàn thành',
                          tasks: controller.doneTasks,
                          onToggleTask: (task) => _toggleTask(context, task),
                          onEditTask: (task) => _openEditTask(context, task),
                          onDeleteTask: (task) => _confirmDelete(context, task),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
