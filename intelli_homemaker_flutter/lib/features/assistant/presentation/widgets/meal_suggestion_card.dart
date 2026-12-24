import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../domain/chat_message.dart';
import '../../domain/shopping_task.dart';

/// Câu báo khi không mở được công thức của một thẻ món.
const String recipeUnavailableMessage = 'Công thức này không còn xem được.';

/// Thẻ một món trợ lý gợi ý, nằm dưới bong bóng trả lời.
class MealSuggestionCard extends StatelessWidget {
  const MealSuggestionCard({
    super.key,
    required this.suggestion,
    required this.onOpenRecipe,
    this.onAddToShopping,
    this.onAddToMealPlan,
    this.onSaveRecipe,
  });

  final MealSuggestionView suggestion;
  final ValueChanged<String> onOpenRecipe;
  final ValueChanged<MealSuggestionView>? onAddToShopping;

  /// Thêm món vào lịch ăn. Chỉ hiện với món có công thức trong app.
  final ValueChanged<MealSuggestionView>? onAddToMealPlan;

  /// Tạo bản nháp công thức để lưu món AI tự nghĩ (`recipeId == null`).
  final ValueChanged<MealSuggestionView>? onSaveRecipe;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final recipeId = suggestion.recipeId;
    final hasShoppingAction =
        (suggestion.missingItems.isNotEmpty ||
            unmatchedMissingNames(suggestion).isNotEmpty) &&
        onAddToShopping != null;
    final hasMealPlanAction = recipeId != null && onAddToMealPlan != null;
    final hasSaveRecipeAction = recipeId == null && onSaveRecipe != null;
    final hasActions =
        recipeId != null || hasShoppingAction || hasSaveRecipeAction;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(suggestion.name, style: textTheme.titleMedium),
            if (suggestion.reason.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                suggestion.reason,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            if (suggestion.useSoon.isNotEmpty)
              _IngredientLine(
                icon: Icons.schedule_outlined,
                iconColor: AppColors.warning,
                label: 'Dùng sớm',
                value: suggestion.useSoon.join(', '),
              ),
            _IngredientLine(
              icon: Icons.check_circle_outline,
              iconColor: AppColors.onPrimaryContainer,
              label: 'Đã có',
              value: suggestion.have.isEmpty
                  ? 'Chưa có gì'
                  : suggestion.have.join(', '),
            ),
            _IngredientLine(
              icon: suggestion.missing.isEmpty
                  ? Icons.task_alt_outlined
                  : Icons.shopping_basket_outlined,
              iconColor: suggestion.missing.isEmpty
                  ? AppColors.onPrimaryContainer
                  : AppColors.danger,
              label: 'Còn thiếu',
              value: suggestion.missing.isEmpty
                  ? 'Không thiếu gì'
                  : suggestion.missing.join(', '),
            ),
            if (recipeId == null) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.info_outline,
                      size: AppIconSize.sm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Chưa có công thức trong app',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (hasActions) ...[
              const Divider(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (hasShoppingAction)
                    FilledButton.tonalIcon(
                      onPressed: () => onAddToShopping!(suggestion),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: AppColors.onPrimaryContainer,
                        minimumSize: const Size(0, AppTouchTarget.min),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                      ),
                      icon: const ExcludeSemantics(
                        child: Icon(
                          Icons.add_shopping_cart_outlined,
                          size: AppIconSize.md,
                        ),
                      ),
                      label: const Text('Thêm vào đi chợ'),
                    ),
                  if (hasMealPlanAction)
                    OutlinedButton.icon(
                      onPressed: () => onAddToMealPlan!(suggestion),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onPrimaryContainer,
                        side: const BorderSide(color: AppColors.outline),
                        minimumSize: const Size(0, AppTouchTarget.min),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                      ),
                      icon: const ExcludeSemantics(
                        child: Icon(
                          Icons.event_available_outlined,
                          size: AppIconSize.md,
                        ),
                      ),
                      label: const Text('Thêm vào lịch ăn'),
                    ),
                  if (hasSaveRecipeAction)
                    OutlinedButton.icon(
                      onPressed: () => onSaveRecipe!(suggestion),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onPrimaryContainer,
                        side: const BorderSide(color: AppColors.outline),
                        minimumSize: const Size(0, AppTouchTarget.min),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                      ),
                      icon: const ExcludeSemantics(
                        child: Icon(
                          Icons.bookmark_add_outlined,
                          size: AppIconSize.md,
                        ),
                      ),
                      label: const Text('Lưu công thức'),
                    ),
                  if (recipeId != null)
                    OutlinedButton.icon(
                      onPressed: () => onOpenRecipe(recipeId),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onPrimaryContainer,
                        side: const BorderSide(color: AppColors.outline),
                        minimumSize: const Size(0, AppTouchTarget.min),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                      ),
                      icon: const ExcludeSemantics(
                        child: Icon(
                          Icons.menu_book_outlined,
                          size: AppIconSize.md,
                        ),
                      ),
                      label: const Text('Xem công thức'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IngredientLine extends StatelessWidget {
  const _IngredientLine({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: ExcludeSemantics(
              child: Icon(icon, size: AppIconSize.sm, color: iconColor),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
