// Tệp: task_section.dart
import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';
import '../mock/tasks_model.dart';
import 'task_card.dart';

class TaskSection extends StatelessWidget {
  final String sectionTitle; // "TO BUY" hoặc "DONE"
  final List<TaskItem> tasks;
  final Function(TaskItem) onToggleTask;
  final Function(TaskItem) onEditTask;
  final Function(TaskItem) onDeleteTask;

  const TaskSection({
    super.key,
    required this.sectionTitle,
    required this.tasks,
    required this.onToggleTask,
    required this.onEditTask,
    required this.onDeleteTask,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty && sectionTitle == 'DONE') {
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
                'Nothing here. Tap + to add a task.',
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
