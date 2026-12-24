import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/assistant_controller.dart';
import '../../application/fridge_proposal_controller.dart';
import '../../domain/chat_message.dart';
import 'fridge_proposal_card.dart';
import '../actions/action_proposal_registry.dart';
import 'action_proposal_card.dart';
import 'meal_suggestion_card.dart';

/// Danh sách bong bóng tin nhắn, tin mới nhất ở dưới cùng.
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.controller,
    required this.fridge,
    required this.registry,
    required this.onOpenRecipe,
    required this.onOpenFridge,
    required this.onAddToShopping,
    required this.onAddToMealPlan,
    required this.onSaveRecipe,
    required this.onConfirmAction,
  });

  final VoidCallback onOpenFridge;

  final AssistantController controller;
  final FridgeProposalController fridge;
  final ActionProposalRegistry registry;
  final ValueChanged<String> onOpenRecipe;
  final ValueChanged<MealSuggestionView> onAddToShopping;
  final ValueChanged<MealSuggestionView> onAddToMealPlan;
  final ValueChanged<MealSuggestionView> onSaveRecipe;
  final ValueChanged<AssistantActionView> onConfirmAction;

  @override
  Widget build(BuildContext context) {
    final messages = controller.messages;
    if (messages.isEmpty) {
      return const Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: EmptyStateView(
            icon: Icons.chat_bubble_outline,
            title: 'Hỏi trợ lý về đồ trong tủ',
            description: 'Ví dụ: "Tủ còn gì?" hoặc "Hôm nay nấu gì?"',
          ),
        ),
      );
    }

    final rows = <Widget>[
      for (final message in messages) ...[
        _Bubble(message: message),
        for (final suggestion in message.suggestions)
          MealSuggestionCard(
            suggestion: suggestion,
            onOpenRecipe: onOpenRecipe,
            onAddToShopping: onAddToShopping,
            onAddToMealPlan: onAddToMealPlan,
            onSaveRecipe: onSaveRecipe,
          ),
        for (final action in message.actions)
          if (registry.handlerFor(action.kind) case final handler?)
            ActionProposalCard(
              action: action,
              handler: handler,
              onConfirm: onConfirmAction,
            ),
        if (message.allergyApplied && message.suggestions.isNotEmpty)
          const _AllergyNote(),
        if (message.fridgeProposal case final proposal?)
          FridgeProposalCard(
            proposal: proposal,
            onRemoveLine: (line) => fridge.removeProposalLine(proposal, line),
            onSelectRow: (line, rowId) =>
                fridge.selectStockRow(proposal, line, rowId),
            onConfirm: () => fridge.confirmProposal(proposal),
            onDismiss: () => fridge.dismissProposal(proposal),
            onEdit: (line, change) => fridge.editLine(proposal, line, change),
            searchFoods: fridge.searchFoods,
            onOpenFridge: onOpenFridge,
          ),
        if (message.error != null)
          _ErrorBubble(
            text: message.error!,
            onRetry: message.canRetry && controller.canSend
                ? () => controller.retry(message)
                : null,
          ),
      ],
      if (controller.isSending) const _Typing(),
    ];

    // `reverse` giữ danh sách bám theo tin mới nhất.
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: rows.length,
      itemBuilder: (_, index) => rows[rows.length - 1 - index],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final textTheme = Theme.of(context).textTheme;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        padding: const EdgeInsets.all(AppSpacing.sm),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primaryContainer : AppColors.surface,
          border: isUser ? null : Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: SelectableText(
          message.text,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _AllergyNote extends StatelessWidget {
  const _AllergyNote();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: ExcludeSemantics(
              child: Icon(
                Icons.verified_user_outlined,
                size: AppIconSize.sm,
                color: AppColors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Đã tránh nguyên liệu bạn nói. Hãy tự kiểm tra lại nguyên liệu '
              'trước khi nấu.',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBubble extends StatelessWidget {
  const _ErrorBubble({required this.text, required this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        liveRegion: true,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.dangerContainer,
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.error_outline,
                        size: AppIconSize.md,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      text,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                TextButton.icon(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    minimumSize: const Size(
                      AppTouchTarget.min,
                      AppTouchTarget.min,
                    ),
                  ),
                  icon: const ExcludeSemantics(
                    child: Icon(Icons.refresh, size: AppIconSize.md),
                  ),
                  label: const Text('Thử lại'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(
              child: SizedBox(
                width: AppIconSize.sm,
                height: AppIconSize.sm,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Đang trả lời...',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
