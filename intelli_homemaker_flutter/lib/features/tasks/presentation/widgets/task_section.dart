import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../domain/task_item.dart';
import 'task_card.dart';

class TaskSection extends StatelessWidget {
  const TaskSection({
    super.key,
    required this.sectionTitle,
    required this.tasks,
    required this.onToggleTask,
    required this.onEditTask,
    required this.onDeleteTask,
  });

  final String sectionTitle;
  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onToggleTask;
  final ValueChanged<TaskItem> onEditTask;
  final ValueChanged<TaskItem> onDeleteTask;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty && sectionTitle == 'Đã hoàn thành') {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
          child: Text(
            '$sectionTitle · ${tasks.length}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        if (tasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'Chưa có công việc nào. Chạm + để thêm mới.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ),
          )
        else
          Column(
            children: tasks
                .map(
                  (task) => TaskCard(
                    task: task,
                    onToggle: () => onToggleTask(task),
                    onEdit: () => onEditTask(task),
                    onDelete: () => onDeleteTask(task),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
