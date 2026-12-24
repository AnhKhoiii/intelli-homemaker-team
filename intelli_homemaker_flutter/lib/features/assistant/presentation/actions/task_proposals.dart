import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../tasks/domain/task_draft.dart';
import '../../application/action_proposal_controller.dart';
import '../../application/assistant_task_actions.dart';
import '../../domain/assistant_failure.dart';
import '../../domain/chat_message.dart';
import '../widgets/day_choice_chips.dart';
import '../widgets/family_task_sheet.dart';
import '../widgets/shopping_task_sheet.dart';
import 'action_proposal_handler.dart';

/// Tạo việc đi chợ cho một món, người dùng chọn người làm và hạn trong sheet.
class CreateShoppingTaskProposal implements ActionProposalHandler {
  const CreateShoppingTaskProposal(this._actions, this._tasks);

  final ActionProposalController _actions;
  final AssistantTaskActions _tasks;

  @override
  AssistantActionKind get kind => AssistantActionKind.createShoppingTask;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final date = action.date;
    final day = date == null ? '' : dayPhrase(date, now);
    final name = action.meal.name;
    return ActionCardContent(
      title: day.isEmpty
          ? 'Tạo việc đi chợ cho "$name"'
          : 'Tạo việc đi chợ cho "$name", hạn $day',
      icon: Icons.shopping_cart_outlined,
      confirmLabel: 'Xác nhận',
      confirmIcon: Icons.check,
    );
  }

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) => [
    const SizedBox(height: AppSpacing.xxs),
    Text('Cần mua: ${action.meal.missing.join(', ')}'),
    const Text(
      'Bạn chọn người làm và hạn khi xác nhận.',
      style: TextStyle(color: AppColors.textSecondary),
    ),
  ];

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (!_actions.isFamilyCurrent) {
      rejectFamilyChanged(_actions, chatContext, action);
      return;
    }
    final created = await showShoppingTaskSheet(
      chatContext,
      suggestion: action.meal,
      tasks: _tasks,
      isFamilyCurrent: () => _actions.isFamilyCurrent,
      initialDueDate: action.date,
    );
    if (created == true && chatContext.mounted) {
      _actions.markDone(action, 'Đã tạo việc đi chợ.');
    }
  }
}

/// Tạo một công việc gia đình, người dùng chỉnh thông tin trong sheet.
class CreateFamilyTaskProposal implements ActionProposalHandler {
  const CreateFamilyTaskProposal(this._actions, this._tasks);

  final ActionProposalController _actions;
  final AssistantTaskActions _tasks;

  @override
  AssistantActionKind get kind => AssistantActionKind.createFamilyTask;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final date = action.date;
    final day = date == null ? '' : dayPhrase(date, now);
    final rawTitle = action.title?.trim().isNotEmpty == true
        ? action.title!
        : action.meal.name;
    final title = stripTaskControlTags(rawTitle);
    return ActionCardContent(
      title: day.isEmpty
          ? 'Tạo công việc: "$title"'
          : 'Tạo công việc: "$title", hạn $day',
      icon: Icons.add_task_outlined,
      confirmLabel: 'Tạo công việc',
      confirmIcon: Icons.add_task_outlined,
    );
  }

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) {
    final desc = stripTaskControlTags(action.description ?? '');
    return [
      if (desc.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xxs),
        Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis),
      ],
      const SizedBox(height: AppSpacing.xxs),
      const Text(
        'Bạn chọn người làm và chỉnh thông tin khi tạo.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    ];
  }

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (!_actions.isFamilyCurrent) {
      rejectFamilyChanged(_actions, chatContext, action);
      return;
    }
    final created = await showFamilyTaskSheet(
      chatContext,
      initialTitle: action.title ?? action.meal.name,
      initialDescription: action.description,
      initialDueDate: action.date,
      tasks: _tasks,
      isFamilyCurrent: () => _actions.isFamilyCurrent,
    );
    if (created == true && chatContext.mounted) {
      _actions.markDone(action, 'Đã tạo công việc.');
    }
  }
}

/// Cập nhật một công việc có sẵn.
class UpdateTaskProposal implements ActionProposalHandler {
  const UpdateTaskProposal(this._actions, this._tasks);

  final ActionProposalController _actions;
  final AssistantTaskActions _tasks;

  @override
  AssistantActionKind get kind => AssistantActionKind.updateTask;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) =>
      ActionCardContent(
        title: 'Cập nhật công việc: "${actionTargetName(action)}"',
        icon: Icons.edit_note_outlined,
        confirmLabel: 'Xác nhận',
        confirmIcon: Icons.check,
      );

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) {
    final date = action.date;
    final day = date == null ? null : dayPhrase(date, now);
    final newTitle = stripTaskControlTags(action.title ?? '');
    final target = stripTaskControlTags(action.targetLabel ?? '');
    final desc = stripTaskControlTags(action.description ?? '');
    return [
      if (action.isCompleted == true) ...[
        const SizedBox(height: AppSpacing.xxs),
        const Text('Đánh dấu hoàn thành'),
      ] else if (action.isCompleted == false) ...[
        const SizedBox(height: AppSpacing.xxs),
        const Text('Mở lại công việc'),
      ],
      if (newTitle.isNotEmpty && newTitle != target) ...[
        const SizedBox(height: AppSpacing.xxs),
        Text('Tên mới: $newTitle'),
      ],
      if (desc.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xxs),
        Text('Mô tả: $desc', maxLines: 2, overflow: TextOverflow.ellipsis),
      ],
      if (day != null) ...[
        const SizedBox(height: AppSpacing.xxs),
        Text('Hạn mới: $day'),
      ],
    ];
  }

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    final taskId = action.targetId;
    if (taskId == null) return;
    final result = await _actions.run(
      action,
      fallbackErrorMessage: AssistantFailure.taskUpdateFailedMessage,
      execute: (_) async {
        await _tasks.update(
          taskId: taskId,
          title: action.title,
          description: action.description,
          dueDate: action.date,
          isCompleted: action.isCompleted,
        );
        return action.isCompleted == true
            ? 'Đã đánh dấu hoàn thành.'
            : 'Đã cập nhật công việc.';
      },
    );
    if (!chatContext.mounted || result.message.isEmpty) return;
    showActionMessage(chatContext, result.message);
  }
}

/// Xóa một công việc, hỏi lại trước khi xóa.
class DeleteTaskProposal implements ActionProposalHandler {
  const DeleteTaskProposal(this._actions, this._tasks);

  final ActionProposalController _actions;
  final AssistantTaskActions _tasks;

  @override
  AssistantActionKind get kind => AssistantActionKind.deleteTask;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final target = actionTargetName(action);
    return ActionCardContent(
      title: 'Xóa công việc: "$target"',
      icon: Icons.delete_outline,
      confirmLabel: 'Xóa công việc',
      confirmIcon: Icons.delete_outline,
      danger: (dialogTitle: 'Xóa công việc?', target: target),
    );
  }

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) => const [];

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    final taskId = action.targetId;
    if (taskId == null) return;
    final result = await _actions.run(
      action,
      fallbackErrorMessage: AssistantFailure.taskDeleteFailedMessage,
      execute: (_) async {
        await _tasks.delete(taskId);
        return 'Đã xóa công việc.';
      },
    );
    if (!chatContext.mounted || result.message.isEmpty) return;
    showActionMessage(chatContext, result.message);
  }
}
