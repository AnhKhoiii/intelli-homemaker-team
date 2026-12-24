import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../domain/task_item.dart';

enum _TaskMenuAction { edit, delete }

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _formatDueDate(DateTime date, int difference) {
    if (difference == 0) return 'Hôm nay';
    if (difference == 1) return 'Ngày mai';
    if (difference == -1) return 'Hôm qua';

    return '${date.day} Thg ${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final daysUntilDue = task.daysUntilDue;
    final isLate = !task.isDone && daysUntilDue != null && daysUntilDue < 0;
    final description = task.description?.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.outline, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            label: 'Đánh dấu hoàn tất ${task.title}',
            checked: task.isDone,
            button: true,
            child: Tooltip(
              message: 'Đánh dấu hoàn tất ${task.title}',
              child: InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: Container(
                  width: AppTouchTarget.min,
                  height: AppTouchTarget.min,
                  alignment: Alignment.center,
                  child: Container(
                    width: AppIconSize.lg,
                    height: AppIconSize.lg,
                    decoration: BoxDecoration(
                      color: task.isDone
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.xs),
                      border: Border.all(
                        color: task.isDone
                            ? AppColors.primary
                            : AppColors.outline,
                        width: 2,
                      ),
                    ),
                    child: task.isDone
                        ? const ExcludeSemantics(
                            child: Icon(
                              Icons.check,
                              size: AppIconSize.sm,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: textTheme.titleSmall?.copyWith(
                    color: task.isDone
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.notes_outlined,
                            size: AppIconSize.sm,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Expanded(
                        child: Text(
                          description,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (task.quantity != null || task.dueDate != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (task.quantity != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.xxs / 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadii.xs),
                          ),
                          child: Text(
                            task.quantity! % 1 == 0
                                ? '${task.quantity!.toInt()} ${task.unit ?? ''}'
                                      .trim()
                                : '${task.quantity} ${task.unit ?? ''}'.trim(),
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      if (task.dueDate != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                isLate
                                    ? Icons.event_busy_outlined
                                    : Icons.calendar_today_outlined,
                                size: AppIconSize.sm,
                                color: isLate
                                    ? AppColors.danger
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              _formatDueDate(task.dueDate!, daysUntilDue!),
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: isLate
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isLate
                                    ? AppColors.danger
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (task.assignee != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Tooltip(
              message: task.assignee!.name,
              child: CircleAvatar(
                radius: AppSpacing.sm + 2,
                backgroundColor: AppColors.primary,
                child: Text(
                  task.assignee!.avatarText,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.xxs),
          PopupMenuButton<_TaskMenuAction>(
            tooltip: 'Tùy chọn cho ${task.title}',
            style: IconButton.styleFrom(
              minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
            ),
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.textSecondary,
              size: AppIconSize.md,
            ),
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            offset: const Offset(0, 40),
            onSelected: (action) {
              switch (action) {
                case _TaskMenuAction.edit:
                  onEdit();
                case _TaskMenuAction.delete:
                  onDelete();
              }
            },
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<_TaskMenuAction>>[
                  PopupMenuItem<_TaskMenuAction>(
                    value: _TaskMenuAction.edit,
                    child: Row(
                      children: [
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.edit_outlined,
                            size: AppIconSize.md,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text('Chỉnh sửa', style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<_TaskMenuAction>(
                    value: _TaskMenuAction.delete,
                    child: Row(
                      children: [
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.delete_outline,
                            size: AppIconSize.md,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Xóa',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
    );
  }
}
