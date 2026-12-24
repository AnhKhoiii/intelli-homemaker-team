import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../domain/task_assignee.dart';

class TaskAssigneeDropdown extends StatelessWidget {
  const TaskAssigneeDropdown({
    super.key,
    required this.selectedAssignee,
    required this.assignees,
    required this.onChanged,
  });

  final TaskAssignee? selectedAssignee;
  final List<TaskAssignee> assignees;
  final ValueChanged<TaskAssignee?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TaskAssignee>(
      initialValue: selectedAssignee,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.textSecondary,
      ),
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: assignees.map((assignee) {
        return DropdownMenuItem<TaskAssignee>(
          value: assignee,
          child: Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.primary,
                child: Text(
                  assignee.avatarText,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(assignee.name, style: const TextStyle(fontSize: 14)),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
