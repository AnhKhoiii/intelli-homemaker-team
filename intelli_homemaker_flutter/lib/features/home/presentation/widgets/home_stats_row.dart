import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';

class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({
    super.key,
    required this.tasksCount,
    required this.expiringCount,
    required this.mealsCount,
    required this.onOpenTasks,
    required this.onOpenFridge,
    required this.onOpenPlan,
  });

  final int tasksCount;
  final int expiringCount;
  final int mealsCount;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenFridge;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Row(
          children: [
            _buildStatCard(
              label: 'Tasks open',
              count: tasksCount,
              icon: Icons.checklist_rtl_outlined,
              onTap: onOpenTasks,
              semanticLabel: '$tasksCount nhiệm vụ đang mở',
              compact: compact,
            ),
            const SizedBox(width: 10),
            _buildStatCard(
              label: 'Expiring soon',
              count: expiringCount,
              icon: Icons.kitchen_outlined,
              onTap: onOpenFridge,
              semanticLabel: '$expiringCount thực phẩm sắp hết hạn',
              compact: compact,
            ),
            const SizedBox(width: 10),
            _buildStatCard(
              label: 'Meals today',
              count: mealsCount,
              icon: Icons.calendar_month_outlined,
              onTap: onOpenPlan,
              semanticLabel: '$mealsCount bữa ăn hôm nay',
              compact: compact,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required IconData icon,
    required VoidCallback onTap,
    required String semanticLabel,
    required bool compact,
  }) {
    return Expanded(
      child: Semantics(
        label: semanticLabel,
        button: true,
        child: Card(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 84),
              child: Padding(
                padding: EdgeInsets.all(
                  compact ? AppSpacing.xs : AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: AppColors.primary, size: 20),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      count.toString(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
