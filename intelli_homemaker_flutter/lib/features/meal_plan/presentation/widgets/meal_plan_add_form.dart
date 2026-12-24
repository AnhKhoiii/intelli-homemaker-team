import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../domain/meal_dish.dart';
import '../../domain/meal_type.dart';

class MealPlanAddForm extends StatelessWidget {
  final MealType mealType;
  final List<MealDish> availableDishes;
  final Set<String> plannedDishIds;
  final ValueChanged<MealDish> onDishSelected;
  final VoidCallback onClose;

  const MealPlanAddForm({
    super.key,
    required this.mealType,
    required this.availableDishes,
    required this.plannedDishIds,
    required this.onDishSelected,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    // Sort suggested meal type matches to top
    final sortedDishes = List<MealDish>.from(availableDishes)
      ..sort((a, b) {
        final aSuggested = a.suggestedMealType == mealType;
        final bSuggested = b.suggestedMealType == mealType;
        if (aSuggested && !bSuggested) return -1;
        if (!aSuggested && bSuggested) return 1;
        return a.name.compareTo(b.name);
      });

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chọn món · ${mealType.title}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: sortedDishes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final dish = sortedDishes[index];
                final isAdded = plannedDishIds.contains(dish.id);
                final isSuggested =
                    dish.suggestedMealType == mealType && !isAdded;

                return InkWell(
                  onTap: isAdded ? null : () => onDishSelected(dish),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isAdded
                          ? AppColors.surfaceVariant.withAlpha(80)
                          : AppColors.surface,
                      border: Border.all(
                        color: isAdded
                            ? AppColors.outline.withAlpha(100)
                            : AppColors.outline,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Opacity(
                          opacity: isAdded ? 0.45 : 1.0,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: dish.imageAssetPath != null
                                ? Image.asset(
                                    dish.imageAssetPath!,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            _buildFallbackImage(),
                                  )
                                : _buildFallbackImage(),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Opacity(
                            opacity: isAdded ? 0.45 : 1.0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dish.name,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${dish.suggestedMealType.title} · ${dish.preparationMinutes} phút',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isAdded)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Đã thêm',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else if (isSuggested)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Gợi ý',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackImage() {
    return Container(
      width: 56,
      height: 56,
      color: AppColors.surfaceVariant,
      child: const Center(
        child: Icon(
          Icons.restaurant_rounded,
          color: AppColors.textSecondary,
          size: 24,
        ),
      ),
    );
  }
}
