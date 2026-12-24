import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/meal_dish.dart';
import '../../domain/meal_type.dart';
import 'meal_plan_dish_card.dart';

class MealPlanSection extends StatelessWidget {
  final MealType mealType;
  final List<MealDish> dishes;
  final VoidCallback onAddPressed;
  final ValueChanged<MealDish> onRemoveDish;

  const MealPlanSection({
    super.key,
    required this.mealType,
    required this.dishes,
    required this.onAddPressed,
    required this.onRemoveDish,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              mealType.title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: onAddPressed,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Thêm món',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Dishes or Empty State
        if (dishes.isEmpty)
          GestureDetector(
            onTap: onAddPressed,
            child: Container(
              height: 76,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.outline,
                  style: BorderStyle.solid,
                ),
              ),
              child: const Center(
                child: Text(
                  'Chưa có món nào được lên kế hoạch',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          )
        else
          Column(
            children: dishes
                .map(
                  (dish) => MealPlanDishCard(
                    dish: dish,
                    onRemove: () => onRemoveDish(dish),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
