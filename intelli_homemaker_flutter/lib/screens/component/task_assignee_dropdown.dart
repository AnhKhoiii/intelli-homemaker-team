import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';
import '../mock/tasks_model.dart';

class AssigneeDropdown extends StatelessWidget {
  final Assignee? selectedAssignee;
  final List<Assignee> assignees;
  final ValueChanged<Assignee?> onChanged;

  const AssigneeDropdown({
    super.key,
    required this.selectedAssignee,
    required this.assignees,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Assignee>(
      value: selectedAssignee,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.textSecondary,
      ),
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: assignees.map((assignee) {
        return DropdownMenuItem<Assignee>(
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
