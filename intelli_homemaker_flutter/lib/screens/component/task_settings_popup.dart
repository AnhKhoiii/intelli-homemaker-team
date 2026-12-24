import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';

class TaskSettingsDialog extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskSettingsDialog({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: AppColors.textSecondary,
                size: 20,
              ),
              title: const Text(
                'Update',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                onEdit();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.danger,
                size: 20,
              ),
              title: const Text(
                'Delete',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.danger,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
