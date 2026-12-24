import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../recipes/domain/meal_type_label.dart';
import '../../../recipes/domain/recipe_draft.dart';
import '../../application/action_proposal_controller.dart';
import '../../application/assistant_recipe_actions.dart';
import '../../domain/assistant_failure.dart';
import '../../domain/chat_message.dart';
import '../widgets/recipe_proposal_sheet.dart';
import 'action_proposal_handler.dart';

/// Phần chi tiết chung của thẻ tạo và sửa công thức.
List<Widget> _draftDetails(AssistantActionView action) {
  final draft = action.recipeDraft;
  if (draft == null) return const [];
  final count = draft.ingredients.length + draft.unmatchedIngredients.length;
  return [
    const SizedBox(height: AppSpacing.xxs),
    Text('$count nguyên liệu • ${draft.steps.length} bước'),
    if (draft.unmatchedIngredients.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.xxs),
      Text(
        '${draft.unmatchedIngredients.length} nguyên liệu chưa có trong danh mục',
        style: const TextStyle(color: AppColors.warning),
      ),
    ],
  ];
}

/// Lưu một công thức mới sau khi người dùng xem và chỉnh trong sheet.
class CreateRecipeProposal implements ActionProposalHandler {
  const CreateRecipeProposal(this._actions, this._recipes);

  final ActionProposalController _actions;
  final AssistantRecipeActions _recipes;

  @override
  AssistantActionKind get kind => AssistantActionKind.createRecipe;

  @override
  ActionCardContent content(
    AssistantActionView action,
    DateTime now,
  ) => ActionCardContent(
    title:
        'Lưu công thức mới: "${action.recipeDraft?.name ?? action.meal.name}"',
    icon: Icons.bookmark_add_outlined,
    confirmLabel: 'Xem & lưu công thức',
    confirmIcon: Icons.bookmark_add_outlined,
  );

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) => _draftDetails(action);

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (!_actions.isFamilyCurrent) {
      rejectFamilyChanged(_actions, chatContext, action);
      return;
    }
    final draft = action.recipeDraft;
    if (draft == null) {
      _actions.markFailed(action, AssistantFailure.recipeCreateFailedMessage);
      showActionMessage(
        chatContext,
        AssistantFailure.recipeCreateFailedMessage,
      );
      return;
    }
    final created = await showRecipeProposalSheet(
      chatContext,
      draft: draft,
      isEditing: false,
      hasFamily: _actions.hasFamily,
      onSave: (submit) async {
        if (!_actions.isFamilyCurrent) {
          throw const AssistantFailure.familyChanged();
        }
        await _recipes.create(
          RecipeDraft(
            name: submit.name,
            description: submit.description,
            mealType: normalizeMealTypeLabel(submit.mealType),
            prepTimeMinutes: submit.prepTimeMinutes,
            servings: submit.servings,
            shareWithFamily: submit.shareWithFamily,
            isPublic: submit.isPublic,
            ingredients: submit.ingredients.map((i) => i.displayLabel).toList(),
            structuredIngredients: submit.ingredients,
            instructions: submit.steps,
          ),
        );
      },
    );
    if (created == true && chatContext.mounted) {
      _actions.markDone(action, 'Đã lưu công thức.');
      showActionMessage(chatContext, 'Đã lưu công thức.');
    }
  }
}

/// Sửa một công thức có sẵn sau khi người dùng xem và chỉnh trong sheet.
class UpdateRecipeProposal implements ActionProposalHandler {
  const UpdateRecipeProposal(this._actions, this._recipes);

  final ActionProposalController _actions;
  final AssistantRecipeActions _recipes;

  @override
  AssistantActionKind get kind => AssistantActionKind.updateRecipe;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) =>
      ActionCardContent(
        title: 'Cập nhật công thức: "${actionTargetName(action)}"',
        icon: Icons.menu_book_outlined,
        confirmLabel: 'Xem & lưu sửa',
        confirmIcon: Icons.edit_outlined,
      );

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) => _draftDetails(action);

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async {
    if (!_actions.isFamilyCurrent) {
      rejectFamilyChanged(_actions, chatContext, action);
      return;
    }
    final recipeId = action.targetId;
    final draft = action.recipeDraft;
    if (recipeId == null || draft == null) {
      _actions.markFailed(action, AssistantFailure.recipeUpdateFailedMessage);
      showActionMessage(
        chatContext,
        AssistantFailure.recipeUpdateFailedMessage,
      );
      return;
    }
    final updated = await showRecipeProposalSheet(
      chatContext,
      draft: draft,
      isEditing: true,
      hasFamily: _actions.hasFamily,
      onSave: (submit) async {
        if (!_actions.isFamilyCurrent) {
          throw const AssistantFailure.familyChanged();
        }
        await _recipes.update(recipeId, submit);
      },
    );
    if (updated == true && chatContext.mounted) {
      _actions.markDone(action, 'Đã cập nhật công thức.');
      showActionMessage(chatContext, 'Đã cập nhật công thức.');
    }
  }
}

/// Xóa một công thức, hỏi lại trước khi xóa.
class DeleteRecipeProposal implements ActionProposalHandler {
  const DeleteRecipeProposal(this._actions, this._recipes);

  final ActionProposalController _actions;
  final AssistantRecipeActions _recipes;

  @override
  AssistantActionKind get kind => AssistantActionKind.deleteRecipe;

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) {
    final target = actionTargetName(action);
    return ActionCardContent(
      title: 'Xóa công thức: "$target"',
      icon: Icons.delete_outline,
      confirmLabel: 'Xóa công thức',
      confirmIcon: Icons.delete_outline,
      danger: (dialogTitle: 'Xóa công thức?', target: target),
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
    final recipeId = action.targetId;
    if (recipeId == null) return;
    final result = await _actions.run(
      action,
      fallbackErrorMessage: AssistantFailure.recipeDeleteFailedMessage,
      execute: (_) async {
        await _recipes.delete(recipeId);
        return 'Đã xóa công thức.';
      },
    );
    if (!chatContext.mounted || result.message.isEmpty) return;
    showActionMessage(chatContext, result.message);
  }
}
