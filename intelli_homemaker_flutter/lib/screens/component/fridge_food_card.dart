import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';
import '../mock/food_model.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final VoidCallback onLongPress;

  const FoodCard({
    super.key,
    required this.food,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final int daysUntil = food.daysUntilExpires;
    final bool isSoon = daysUntil <= 3;

    Color bgColor;
    Color iconColor;
    IconData categoryIcon;

    switch (food.category) {
      case 'Vegetables':
        bgColor = AppColors.primaryContainer;
        iconColor = AppColors.primary;
        categoryIcon = Icons.eco_outlined;
        break;
      case 'Meat':
        bgColor = const Color(0xFFFEE2E2);
        iconColor = const Color(0xFFB3261E);
        categoryIcon = Icons.set_meal_outlined;
        break;
      case 'Dairy':
        bgColor = const Color(0xFFE0F2FE);
        iconColor = const Color(0xFF0369A1);
        categoryIcon = Icons.water_drop_outlined;
        break;
      default:
        bgColor = const Color(0xFFF5F5F4);
        iconColor = const Color(0xFF57534E);
        categoryIcon = Icons.inventory_2_outlined;
    }

    String tagText;
    if (daysUntil < 0) {
      tagText = 'Expired';
    } else if (daysUntil == 0) {
      tagText = 'Expires today';
    } else if (isSoon) {
      tagText = 'Expires in ${daysUntil}d';
    } else {
      tagText = 'Fresh · ${daysUntil}d';
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.04),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: food.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          food.imageUrl!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(categoryIcon, size: 40, color: iconColor),
              ),
            ),
            const SizedBox(height: 10),

            // Tên thực phẩm
            Text(
              food.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Khối lượng / Số lượng
            Text(
              '${food.quantity.toInt()} ${food.unit}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),

            // Hạn sử dụng
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSoon
                    ? AppColors.dangerContainer
                    : AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isSoon ? AppColors.danger : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    tagText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isSoon ? AppColors.danger : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
