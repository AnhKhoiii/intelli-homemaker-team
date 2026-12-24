import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../meal_plan/domain/meal_type.dart';
import 'day_choice_chips.dart';

/// Ngày và bữa người dùng chọn để thêm một món vào lịch ăn.
typedef MealPlanSlot = ({DateTime date, MealType mealType});

/// Mở sheet chọn ngày và bữa. `null` khi người dùng đóng sheet.
Future<MealPlanSlot?> showAddToMealPlanSheet(
  BuildContext context, {
  required String dishName,
  DateTime? now,
  bool isUnsavedMeal = false,
}) {
  return showModalBottomSheet<MealPlanSlot>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AddToMealPlanSheet(
      dishName: dishName,
      now: now ?? DateTime.now(),
      isUnsavedMeal: isUnsavedMeal,
    ),
  );
}

/// Bữa mặc định theo giờ hiện tại.
MealType defaultMealType(DateTime now) => now.hour < 10
    ? MealType.breakfast
    : now.hour < 14
    ? MealType.lunch
    : MealType.dinner;

class AddToMealPlanSheet extends StatefulWidget {
  const AddToMealPlanSheet({
    super.key,
    required this.dishName,
    required this.now,
    this.isUnsavedMeal = false,
  });

  final String dishName;
  final DateTime now;
  final bool isUnsavedMeal;

  @override
  State<AddToMealPlanSheet> createState() => _AddToMealPlanSheetState();
}

class _AddToMealPlanSheetState extends State<AddToMealPlanSheet> {
  late final DateTime _today = DateTime(
    widget.now.year,
    widget.now.month,
    widget.now.day,
  );
  late DateTime _date = _today;
  late MealType _mealType = defaultMealType(widget.now);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Thêm vào lịch ăn', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(widget.dishName, style: textTheme.bodyLarge),
                if (widget.isUnsavedMeal)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(AppRadii.xs),
                    ),
                    child: Text(
                      'Món tự do',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Ngày', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            DayChoiceChips(
              today: _today,
              selected: _date,
              onChanged: (day) => setState(() => _date = day),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Bữa', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final type in MealType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _mealType == type,
                    onSelected: (_) => setState(() => _mealType = type),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).pop<MealPlanSlot>((date: _date, mealType: _mealType)),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppTouchTarget.min),
              ),
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('Thêm vào lịch ăn'),
            ),
          ],
        ),
      ),
    );
  }
}
