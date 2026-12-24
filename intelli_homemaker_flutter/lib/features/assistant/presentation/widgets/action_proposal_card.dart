import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../domain/chat_message.dart';
import '../actions/action_proposal_handler.dart';

/// Thẻ một việc trợ lý đề xuất. Chỉ làm khi người dùng bấm xác nhận. Thẻ giữ
/// khung, vòng chờ, dòng ghi chú và hộp thoại xóa. Nội dung từng loại do
/// [handler] quyết định.
class ActionProposalCard extends StatelessWidget {
  const ActionProposalCard({
    super.key,
    required this.action,
    required this.handler,
    required this.onConfirm,
    this.now,
  });

  final AssistantActionView action;
  final ActionProposalHandler handler;
  final ValueChanged<AssistantActionView> onConfirm;

  /// Mốc so ngày, để test cố định được "hôm nay", "ngày mai".
  final DateTime? now;

  Future<void> _handlePressed(
    BuildContext context,
    ActionCardContent content,
  ) async {
    final danger = content.danger;
    if (danger != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(danger.dialogTitle),
          content: Text(
            'Bạn có chắc muốn xóa "${danger.target}"? Hành động này không thể hoàn tác.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AppTouchTarget.min,
                  AppTouchTarget.min,
                ),
              ),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                minimumSize: const Size(
                  AppTouchTarget.min,
                  AppTouchTarget.min,
                ),
              ),
              child: const Text('Xóa'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    onConfirm(action);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final referenceNow = now ?? DateTime.now();
    final content = handler.content(action, referenceNow);
    final isDanger = content.danger != null;
    final note = action.note;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      color: isDanger
          ? AppColors.dangerContainer.withValues(alpha: 0.45)
          : AppColors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  content.icon,
                  size: 20,
                  color: isDanger ? AppColors.danger : null,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(content.title, style: textTheme.titleSmall),
                ),
              ],
            ),
            ...handler.details(context, action, referenceNow),
            if (note != null && action.status != ActionStatus.working) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                note,
                style: TextStyle(
                  color: action.status == ActionStatus.failed
                      ? AppColors.danger
                      : AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: _trailing(context, content),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trailing(BuildContext context, ActionCardContent content) {
    final isDanger = content.danger != null;
    return switch (action.status) {
      ActionStatus.pending => FilledButton.icon(
        onPressed: () => _handlePressed(context, content),
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
          backgroundColor: isDanger ? AppColors.danger : null,
          foregroundColor: isDanger ? AppColors.onPrimary : null,
        ),
        icon: Icon(content.confirmIcon),
        label: Text(content.confirmLabel),
      ),
      ActionStatus.working => const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      ActionStatus.done => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: AppColors.success, size: 20),
          SizedBox(width: AppSpacing.xxs),
          Text('Đã xong'),
        ],
      ),
      ActionStatus.failed => OutlinedButton.icon(
        onPressed: () => _handlePressed(context, content),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
          foregroundColor: isDanger ? AppColors.danger : null,
        ),
        icon: const Icon(Icons.refresh),
        label: const Text('Thử lại'),
      ),
    };
  }
}
