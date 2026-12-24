import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';
import '../mock/meal_plan_model.dart';
import 'meal_plan_dish_card.dart';
import 'meal_plan_add_form.dart';

class MealAreaSection extends StatelessWidget {
  final String title;
  final List<Dish> plannedDishes;
  final List<Dish> allAvailableDishes;
  final Function(Dish) onRemoveDish;
  final Function(Dish) onAddDish;
  final Function(Dish) onDishTap;

  const MealAreaSection({
    super.key,
    required this.title,
    required this.plannedDishes,
    required this.allAvailableDishes,
    required this.onRemoveDish,
    required this.onAddDish,
    required this.onDishTap,
  });

  void _openAddDishModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddDishForm(
        mealType: title,
        availableDishes: allAvailableDishes,
        currentPlannedDishIds: plannedDishes.map((e) => e.id).toList(),
        onDishSelected: (dish) {
          onAddDish(dish);
          Navigator.pop(ctx);
        },
        onClose: () => Navigator.pop(ctx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: () => _openAddDishModal(context),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Add Dish',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (plannedDishes.isEmpty)
          _buildEmptyState(context)
        else
          Column(
            children: plannedDishes
                .map(
                  (dish) => DishCard(
                    dish: dish,
                    onRemove: () => onRemoveDish(dish),
                    onTap: () => onDishTap(dish),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return GestureDetector(
      onTap: () => _openAddDishModal(context),
      child: Container(
        height: 80,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryContainer, width: 2),
        ),
        child: const Center(
          child: Text(
            'Nothing planned yet',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
