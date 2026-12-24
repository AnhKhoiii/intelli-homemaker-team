import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../meal_plan/domain/meal_type.dart';
import '../../../tasks/domain/task_draft.dart';
import '../../domain/chat_message.dart';
import 'day_choice_chips.dart';

/// Thẻ một việc trợ lý đề xuất. Chỉ làm khi người dùng bấm xác nhận.
class ActionProposalCard extends StatelessWidget {
  const ActionProposalCard({
    super.key,
    required this.action,
    required this.onConfirm,
    this.now,
  });

  final AssistantActionView action;
  final ValueChanged<AssistantActionView> onConfirm;

  /// Mốc so ngày, để test cố định được "hôm nay", "ngày mai".
  final DateTime? now;

  static String _targetName(AssistantActionView action) {
    final target = action.targetLabel?.trim() ?? '';
    if (target.isNotEmpty) return target;
    final title = action.title?.trim() ?? '';
    if (title.isNotEmpty) return stripTaskControlTags(title);
    return action.meal.name;
  }

  /// Câu mô tả đề xuất, ví dụ `Thêm "Canh chua" vào bữa tối ngày mai`.
  static String describe(AssistantActionView action, DateTime now) {
    final date = action.date;
    final day = date == null ? '' : dayPhrase(date, now);
    final name = action.meal.name;
    return switch (action.kind) {
      AssistantActionKind.addToMealPlan =>
        day.isEmpty
            ? 'Thêm "$name" vào ${action.mealType?.label.toLowerCase() ?? 'bữa'}'
            : 'Thêm "$name" vào ${action.mealType?.label.toLowerCase() ?? 'bữa'} '
                  '$day',
      AssistantActionKind.updateMealPlan =>
        (action.targetLabel?.trim().isNotEmpty == true)
            ? 'Sửa lịch ăn: ${action.targetLabel!.trim()}'
            : (day.isEmpty ? 'Sửa lịch ăn' : 'Sửa lịch ăn $day'),
      AssistantActionKind.deleteMealPlan =>
        'Xóa lịch ăn: ${_targetName(action)}',
      AssistantActionKind.createShoppingTask =>
        day.isEmpty
            ? 'Tạo việc đi chợ cho "$name"'
            : 'Tạo việc đi chợ cho "$name", hạn $day',
      AssistantActionKind.createFamilyTask => () {
        final rawTitle = action.title?.trim().isNotEmpty == true
            ? action.title!
            : name;
        final title = stripTaskControlTags(rawTitle);
        return day.isEmpty
            ? 'Tạo công việc: "$title"'
            : 'Tạo công việc: "$title", hạn $day';
      }(),
      AssistantActionKind.updateTask =>
        'Cập nhật công việc: "${_targetName(action)}"',
      AssistantActionKind.deleteTask =>
        'Xóa công việc: "${_targetName(action)}"',
      AssistantActionKind.createRecipe =>
        'Lưu công thức mới: "${action.recipeDraft?.name ?? name}"',
      AssistantActionKind.updateRecipe =>
        'Cập nhật công thức: "${_targetName(action)}"',
      AssistantActionKind.deleteRecipe =>
        'Xóa công thức: "${_targetName(action)}"',
    };
  }

  bool get _isDangerAction =>
      action.kind == AssistantActionKind.deleteMealPlan ||
      action.kind == AssistantActionKind.deleteTask ||
      action.kind == AssistantActionKind.deleteRecipe;

  IconData get _leadingIcon => switch (action.kind) {
    AssistantActionKind.addToMealPlan => Icons.event_available_outlined,
    AssistantActionKind.updateMealPlan => Icons.edit_calendar_outlined,
    AssistantActionKind.deleteMealPlan => Icons.event_busy_outlined,
    AssistantActionKind.createShoppingTask => Icons.shopping_cart_outlined,
    AssistantActionKind.createFamilyTask => Icons.add_task_outlined,
    AssistantActionKind.updateTask => Icons.edit_note_outlined,
    AssistantActionKind.deleteTask => Icons.delete_outline,
    AssistantActionKind.createRecipe => Icons.bookmark_add_outlined,
    AssistantActionKind.updateRecipe => Icons.menu_book_outlined,
    AssistantActionKind.deleteRecipe => Icons.delete_outline,
  };

  Future<void> _handlePressed(BuildContext context) async {
    if (_isDangerAction) {
      final dialogTitle = switch (action.kind) {
        AssistantActionKind.deleteTask => 'Xóa công việc?',
        AssistantActionKind.deleteRecipe => 'Xóa công thức?',
        _ => 'Xóa lịch ăn?',
      };
      final target = _targetName(action);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogTitle),
          content: Text(
            'Bạn có chắc muốn xóa "$target"? Hành động này không thể hoàn tác.',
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
    final note = action.note;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      color: _isDangerAction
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
                  _leadingIcon,
                  size: 20,
                  color: _isDangerAction ? AppColors.danger : null,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    describe(action, referenceNow),
                    style: textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            ..._details(context, textTheme, referenceNow),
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
            Align(alignment: Alignment.centerRight, child: _trailing(context)),
          ],
        ),
      ),
    );
  }

  List<Widget> _details(
    BuildContext context,
    TextTheme textTheme,
    DateTime referenceNow,
  ) {
    final day = action.date == null
        ? null
        : dayPhrase(action.date!, referenceNow);
    switch (action.kind) {
      case AssistantActionKind.addToMealPlan:
        final showBadges =
            action.isUnsavedMeal || action.mealType == MealType.snack;
        if (!showBadges) return const [];
        return [
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (action.isUnsavedMeal)
                _Badge(
                  label: 'Món tự do',
                  background: AppColors.warningContainer,
                  foreground: AppColors.warning,
                  style: textTheme.labelSmall,
                ),
              if (action.mealType == MealType.snack)
                _Badge(
                  label: 'Bữa phụ',
                  background: AppColors.surface,
                  foreground: AppColors.onPrimaryContainer,
                  style: textTheme.labelSmall,
                ),
            ],
          ),
        ];
      case AssistantActionKind.updateMealPlan:
        final parts = <String>[
          '"${action.meal.name}"',
          if (action.mealType != null) action.mealType!.label,
          ?day,
        ];
        return [
          const SizedBox(height: AppSpacing.xxs),
          Text('Mới: ${parts.join(' • ')}'),
          if (action.isUnsavedMeal) ...[
            const SizedBox(height: AppSpacing.xxs),
            Align(
              alignment: Alignment.centerLeft,
              child: _Badge(
                label: 'Món tự do',
                background: AppColors.warningContainer,
                foreground: AppColors.warning,
                style: textTheme.labelSmall,
              ),
            ),
          ],
        ];
      case AssistantActionKind.deleteMealPlan:
        return const [];
      case AssistantActionKind.createShoppingTask:
        return [
          const SizedBox(height: AppSpacing.xxs),
          Text('Cần mua: ${action.meal.missing.join(', ')}'),
          const Text(
            'Bạn chọn người làm và hạn khi xác nhận.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ];
      case AssistantActionKind.createFamilyTask:
        final desc = stripTaskControlTags(action.description ?? '');
        return [
          if (desc.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Bạn chọn người làm và chỉnh thông tin khi tạo.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ];
      case AssistantActionKind.updateTask:
        final cleanNewTitle = stripTaskControlTags(action.title ?? '');
        final cleanTarget = stripTaskControlTags(action.targetLabel ?? '');
        final cleanDesc = stripTaskControlTags(action.description ?? '');
        return [
          if (action.isCompleted == true) ...[
            const SizedBox(height: AppSpacing.xxs),
            const Text('Đánh dấu hoàn thành'),
          ] else if (action.isCompleted == false) ...[
            const SizedBox(height: AppSpacing.xxs),
            const Text('Mở lại công việc'),
          ],
          if (cleanNewTitle.isNotEmpty && cleanNewTitle != cleanTarget) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text('Tên mới: $cleanNewTitle'),
          ],
          if (cleanDesc.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Mô tả: $cleanDesc',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (day != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text('Hạn mới: $day'),
          ],
        ];
      case AssistantActionKind.deleteTask:
        return const [];
      case AssistantActionKind.createRecipe:
      case AssistantActionKind.updateRecipe:
        final draft = action.recipeDraft;
        if (draft == null) return const [];
        final ingCount =
            draft.ingredients.length + draft.unmatchedIngredients.length;
        return [
          const SizedBox(height: AppSpacing.xxs),
          Text('$ingCount nguyên liệu • ${draft.steps.length} bước'),
          if (draft.unmatchedIngredients.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              '${draft.unmatchedIngredients.length} nguyên liệu chưa có trong danh mục',
              style: const TextStyle(color: AppColors.warning),
            ),
          ],
        ];
      case AssistantActionKind.deleteRecipe:
        return const [];
    }
  }

  Widget _trailing(BuildContext context) => switch (action.status) {
    ActionStatus.pending => _pendingButton(context),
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
      onPressed: () => _handlePressed(context),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
        foregroundColor: _isDangerAction ? AppColors.danger : null,
      ),
      icon: const Icon(Icons.refresh),
      label: const Text('Thử lại'),
    ),
  };

  Widget _pendingButton(BuildContext context) {
    final label = switch (action.kind) {
      AssistantActionKind.addToMealPlan ||
      AssistantActionKind.createShoppingTask ||
      AssistantActionKind.updateTask => 'Xác nhận',
      AssistantActionKind.updateMealPlan => 'Xác nhận sửa',
      AssistantActionKind.deleteMealPlan => 'Xóa lịch ăn',
      AssistantActionKind.createFamilyTask => 'Tạo công việc',
      AssistantActionKind.deleteTask => 'Xóa công việc',
      AssistantActionKind.createRecipe => 'Xem & lưu công thức',
      AssistantActionKind.updateRecipe => 'Xem & lưu sửa',
      AssistantActionKind.deleteRecipe => 'Xóa công thức',
    };
    final icon = switch (action.kind) {
      AssistantActionKind.deleteMealPlan ||
      AssistantActionKind.deleteTask ||
      AssistantActionKind.deleteRecipe => Icons.delete_outline,
      AssistantActionKind.createFamilyTask => Icons.add_task_outlined,
      AssistantActionKind.updateMealPlan ||
      AssistantActionKind.updateRecipe => Icons.edit_outlined,
      AssistantActionKind.createRecipe => Icons.bookmark_add_outlined,
      _ => Icons.check,
    };

    return FilledButton.icon(
      onPressed: () => _handlePressed(context),
      style: FilledButton.styleFrom(
        minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
        backgroundColor: _isDangerAction ? AppColors.danger : null,
        foregroundColor: _isDangerAction ? AppColors.onPrimary : null,
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
    this.style,
  });

  final String label;
  final Color background;
  final Color foreground;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.xs),
      ),
      child: Text(
        label,
        style: style?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
