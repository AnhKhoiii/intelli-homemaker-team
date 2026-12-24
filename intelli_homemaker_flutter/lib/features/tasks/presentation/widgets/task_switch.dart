import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../domain/task_item.dart';

class TaskSwitch extends StatelessWidget {
  const TaskSwitch({
    super.key,
    required this.currentScope,
    required this.onScopeChanged,
  });

  final TaskScope currentScope;
  final ValueChanged<TaskScope> onScopeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTab(TaskScope.family, 'Gia đình'),
          _buildTab(TaskScope.personal, 'Cá nhân'),
        ],
      ),
    );
  }

  Widget _buildTab(TaskScope scope, String label) {
    final isActive = currentScope == scope;
    return Expanded(
      child: Semantics(
        selected: isActive,
        button: true,
        label: label,
        child: InkWell(
          onTap: () => onScopeChanged(scope),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.onPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
