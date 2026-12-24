import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';

class HomeStatsRow extends StatelessWidget {
  final int tasksCount;
  final int expiringCount;
  final int mealsCount;
  final Function(int) onTabSelect;

  const HomeStatsRow({
    super.key,
    required this.tasksCount,
    required this.expiringCount,
    required this.mealsCount,
    required this.onTabSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard(
          'Tasks open',
          tasksCount,
          Icons.checklist_rtl_outlined,
          1,
        ), // Tasks
        const SizedBox(width: 10),
        _buildStatCard(
          'Expiring soon',
          expiringCount,
          Icons.kitchen_outlined,
          2,
        ), // Fridge
        const SizedBox(width: 10),
        _buildStatCard(
          'Meals today',
          mealsCount,
          Icons.calendar_month_outlined,
          3,
        ), // Plan
      ],
    );
  }

  Widget _buildStatCard(String label, int count, IconData icon, int tabIndex) {
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelect(tabIndex),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withOpacity(0.04),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.primary, size: 18),
              const SizedBox(height: 12),
              Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
