import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';

class TaskSwitch extends StatelessWidget {
  final String currentScope; // 'family' hoặc 'personal'
  final ValueChanged<String> onScopeChanged;

  const TaskSwitch({
    super.key,
    required this.currentScope,
    required this.onScopeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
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
      child: Row(
        children: [
          _buildTab('family', 'Family Group'),
          _buildTab('personal', 'Personal'),
        ],
      ),
    );
  }

  Widget _buildTab(String scopeValue, String label) {
    final isActive = currentScope == scopeValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => onScopeChanged(scopeValue),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive ? AppColors.onPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
