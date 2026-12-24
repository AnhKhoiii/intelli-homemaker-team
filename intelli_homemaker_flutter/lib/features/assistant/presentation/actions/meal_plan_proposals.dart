import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../meal_plan/domain/meal_type.dart';
import '../../application/action_proposal_controller.dart';
import '../../data/assistant_meal_plan_repository.dart';
import '../../domain/assistant_failure.dart';
import '../../domain/chat_message.dart';
import '../widgets/day_choice_chips.dart';
import 'action_proposal_handler.dart';

const _unsavedBadge = 'Món tự do';

/// Thêm một món vào lịch ăn.
class AddToMealPlanProposal implements ActionProposalHandler {
  const AddToMealPlanProposal(this._actions, this._onMealPlanChanged);

  final ActionProposalController _actions;
  final VoidCallback _onMealPlanChanged;

  @override
  AssistantActionKind get kind => AssistantActionKind.addToMealPlan;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final date = action.date;
    final day = date == null ? '' : dayPhrase(date, now);
    final meal = action.mealType?.label.toLowerCase() ?? 'bữa';
    final name = action.meal.name;
    return ActionCardContent(
      title: day.isEmpty
          ? 'Thêm "$name" vào $meal'
          : 'Thêm "$name" vào $meal $day',
      icon: Icons.event_available_outlined,
      confirmLabel: 'Xác nhận',
      confirmIcon: Icons.check,
    );
  }

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) {
    final showBadges =
        action.isUnsavedMeal || action.mealType == MealType.snack;
    if (!showBadges) return const [];
    final textTheme = Theme.of(context).textTheme;
    return [
      const SizedBox(height: AppSpacing.xxs),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          if (action.isUnsavedMeal) unsavedMealBadge(textTheme),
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
  }

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (action.status == ActionStatus.working ||
        action.status == ActionStatus.done) {
      return;
    }
    final date = action.date;
    if (date == null) {
      _actions.markFailed(action, AssistantFailure.mealPlanFailedMessage);
      showActionMessage(chatContext, AssistantFailure.mealPlanFailedMessage);
      return;
    }
    // Món không có công thức thắng việc đổi gia đình, như trước đây.
    if (action.meal.recipeId == null && !action.isUnsavedMeal) {
      const message = 'Món này chưa có công thức để thêm vào lịch ăn.';
      _actions.markFailed(action, message);
      showActionMessage(chatContext, message);
      return;
    }
    final result = await _actions.run(
      action,
      fallbackErrorMessage: AssistantFailure.mealPlanFailedMessage,
      execute: (_) async {
        final outcome = await _actions.addToMealPlan(
          action.meal,
          date: date,
          mealType: action.mealType ?? MealType.lunch,
          allowUnsaved: action.isUnsavedMeal,
        );
        return switch (outcome) {
          AddToMealPlanOutcome.added => 'Đã thêm vào lịch ăn.',
          AddToMealPlanOutcome.alreadyPlanned => 'Món này đã có trong lịch ăn.',
          AddToMealPlanOutcome.familyChanged =>
            throw const AssistantFailure.familyChanged(),
          // Mọi lỗi ghi đều hiện câu lịch ăn mặc định, kể cả khi repository
          // ném lỗi với câu khác.
          AddToMealPlanOutcome.noRecipe ||
          AddToMealPlanOutcome.failed => throw const AssistantFailure(
            AssistantFailureKind.unavailable,
            AssistantFailure.mealPlanFailedMessage,
          ),
        };
      },
    );
    // Lịch ăn đã đổi thì báo trước, dù màn chat đã đóng.
    if (result.done) _onMealPlanChanged();
    if (!chatContext.mounted || result.message.isEmpty) return;
    showActionMessage(chatContext, result.message);
  }
}

/// Sửa một bữa trong lịch ăn: chuyển, đổi hoặc gộp món.
class UpdateMealPlanProposal implements ActionProposalHandler {
  const UpdateMealPlanProposal(
    this._actions,
    this._mealPlans,
    this._onMealPlanChanged,
  );

  final ActionProposalController _actions;
  final AssistantMealPlanRepository _mealPlans;
  final VoidCallback _onMealPlanChanged;

  @override
  AssistantActionKind get kind => AssistantActionKind.updateMealPlan;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final target = action.targetDish?.name;
    final next = action.newDish?.name;
    final label = action.targetLabel?.trim() ?? '';
    final String title;
    if (next != null && target != null) {
      title = 'Đổi "$target" thành "$next"';
    } else if (next != null) {
      title = 'Thêm "$next"${label.isEmpty ? '' : ' vào $label'}';
    } else if (target != null) {
      title = 'Chuyển "$target"';
    } else if (label.isNotEmpty) {
      title = 'Chuyển cả bữa: $label';
    } else {
      title = 'Chuyển cả bữa';
    }
    return ActionCardContent(
      title: title,
      icon: Icons.edit_calendar_outlined,
      confirmLabel: 'Xác nhận sửa',
      confirmIcon: Icons.edit_outlined,
    );
  }

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) {
    final date = action.date;
    // Phần không đổi ghi là "cùng bữa" hoặc "cùng ngày".
    final String? where = date == null && action.mealType == null
        ? null
        : 'Sang: ${action.mealType?.label ?? 'cùng bữa'}, '
              '${date == null ? 'cùng ngày' : dayPhrase(date, now)}';
    final kept = action.targetDish != null && action.keptDishes.isNotEmpty
        ? 'Giữ nguyên: ${action.keptDishes.join(', ')}'
        : null;
    // Chuyển một món gộp hai phần trên một dòng; đổi món thì Giữ nguyên
    // đứng trước, dòng Sang đứng sau.
    final lines = action.newDish == null
        ? [
            if (where != null || kept != null) [?where, ?kept].join('. '),
          ]
        : [?kept, ?where];
    return [
      for (final line in lines) ...[
        const SizedBox(height: AppSpacing.xxs),
        Text(line),
      ],
      if (action.isUnsavedMeal) ...[
        const SizedBox(height: AppSpacing.xxs),
        Align(
          alignment: Alignment.centerLeft,
          child: unsavedMealBadge(Theme.of(context).textTheme),
        ),
      ],
    ];
  }

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (action.status == ActionStatus.working ||
        action.status == ActionStatus.done) {
      return;
    }
    final entryId = action.targetId;
    if (entryId == null) {
      _actions.markFailed(action, AssistantFailure.mealPlanUpdateFailedMessage);
      showActionMessage(
        chatContext,
        AssistantFailure.mealPlanUpdateFailedMessage,
      );
      return;
    }
    final result = await _actions.run(
      action,
      fallbackErrorMessage: AssistantFailure.mealPlanUpdateFailedMessage,
      execute: (familyId) async {
        final merged = await _mealPlans.changeMeal(
          familyGroupId: familyId,
          entryId: entryId,
          dish: action.targetDish,
          newDish: action.newDish,
          date: action.date,
          mealType: action.mealType,
        );
        return merged
            ? 'Đã chuyển và gộp với món có sẵn.'
            : 'Đã cập nhật lịch ăn.';
      },
    );
    if (result.done) _onMealPlanChanged();
    if (!chatContext.mounted || result.message.isEmpty) return;
    showActionMessage(chatContext, result.message);
  }
}

/// Xóa một bữa trong lịch ăn, hoặc bỏ một món khỏi bữa.
class DeleteMealPlanProposal implements ActionProposalHandler {
  const DeleteMealPlanProposal(
    this._actions,
    this._mealPlans,
    this._onMealPlanChanged,
  );

  final ActionProposalController _actions;
  final AssistantMealPlanRepository _mealPlans;
  final VoidCallback _onMealPlanChanged;

  @override
  AssistantActionKind get kind => AssistantActionKind.deleteMealPlan;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final dish = action.targetDish;
    if (dish != null) {
      final label = action.targetLabel?.trim() ?? '';
      final from = label.isEmpty ? 'bữa ăn' : label;
      return ActionCardContent(
        title: 'Bỏ "${dish.name}" khỏi $from',
        icon: Icons.event_busy_outlined,
        confirmLabel: 'Bỏ món',
        confirmIcon: Icons.delete_outline,
        danger: (dialogTitle: 'Bỏ món khỏi lịch ăn?', target: dish.name),
      );
    }
    final target = actionTargetName(action);
    return ActionCardContent(
      title: 'Xóa lịch ăn: $target',
      icon: Icons.event_busy_outlined,
      confirmLabel: 'Xóa lịch ăn',
      confirmIcon: Icons.delete_outline,
      danger: (dialogTitle: 'Xóa lịch ăn?', target: target),
    );
  }

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) => [
    if (action.targetDish != null && action.keptDishes.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.xxs),
      Text('Giữ nguyên: ${action.keptDishes.join(', ')}'),
    ],
  ];

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (action.status == ActionStatus.working ||
        action.status == ActionStatus.done) {
      return;
    }
    final entryId = action.targetId;
    if (entryId == null) {
      _actions.markFailed(action, AssistantFailure.mealPlanDeleteFailedMessage);
      showActionMessage(
        chatContext,
        AssistantFailure.mealPlanDeleteFailedMessage,
      );
      return;
    }
    final dish = action.targetDish;
    final result = await _actions.run(
      action,
      fallbackErrorMessage: AssistantFailure.mealPlanDeleteFailedMessage,
      execute: (familyId) async {
        if (dish != null) {
          await _mealPlans.removeDish(
            familyGroupId: familyId,
            entryId: entryId,
            dish: dish,
          );
          return 'Đã bỏ món khỏi lịch ăn.';
        }
        await _mealPlans.deleteMealPlanEntry(
          familyGroupId: familyId,
          entryId: entryId,
        );
        return 'Đã xóa lịch ăn.';
      },
    );
    if (result.done) _onMealPlanChanged();
    if (!chatContext.mounted || result.message.isEmpty) return;
    showActionMessage(chatContext, result.message);
  }
}

/// Nhãn "Món tự do" dùng ở hai lớp lịch ăn.
Widget unsavedMealBadge(TextTheme textTheme) => _Badge(
  label: _unsavedBadge,
  background: AppColors.warningContainer,
  foreground: AppColors.warning,
  style: textTheme.labelSmall,
);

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
        style: style?.copyWith(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }
}
