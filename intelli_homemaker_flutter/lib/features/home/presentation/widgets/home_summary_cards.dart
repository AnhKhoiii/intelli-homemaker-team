import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../domain/home_summary.dart';

class TaskSummaryCard extends StatelessWidget {
  const TaskSummaryCard({
    super.key,
    required this.task,
    this.onTap,
  });

  final TaskSummaryItem task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 24,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (task.assigneeName != null &&
                  task.assigneeName!.trim().isNotEmpty) ...[
                const SizedBox(width: AppSpacing.xs),
                AppBadge(
                  label: task.assigneeName!.trim(),
                  variant: AppBadgeVariant.neutral,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ExpiringFoodSummaryCard extends StatelessWidget {
  const ExpiringFoodSummaryCard({super.key, required this.item});

  final ExpiringItemSummary item;

  @override
  Widget build(BuildContext context) {
    final isUrgent = item.daysUntilExpiry <= 1;
    final label = item.daysUntilExpiry <= 0
        ? 'Hết hạn hôm nay'
        : 'Còn ${item.daysUntilExpiry} ngày';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.restaurant_outlined,
              size: 24,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppBadge(
              label: label,
              variant: isUrgent
                  ? AppBadgeVariant.danger
                  : AppBadgeVariant.warning,
            ),
          ],
        ),
      ),
    );
  }
}

class UpcomingMealSummaryCard extends StatelessWidget {
  const UpcomingMealSummaryCard({super.key, required this.meal});

  final PlannedMealSummary meal;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.dinner_dining_outlined,
              size: 22,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.dishName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    meal.mealType,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (meal.time != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                meal.time!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
