import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../../../../shared/utils/vietnam_date.dart';
import '../../domain/food_catalog_item.dart';
import '../../domain/fridge_item.dart';
import 'food_icon.dart';

class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.item,
    required this.today,
    this.catalogItem,
    required this.onTap,
    this.onLongPress,
  });

  final FridgeItem item;

  /// Hôm nay theo giờ Việt Nam.
  final DateTime today;
  final FoodCatalogItem? catalogItem;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final category = catalogItem?.categoryName;

    Color bgColor;

    switch (category) {
      case 'Vegetables':
      case 'Rau củ':
        bgColor = AppColors.primaryContainer;
        break;
      case 'Meat':
      case 'Thịt tươi sống':
        bgColor = const Color(0xFFFEE2E2);
        break;
      case 'Dairy':
      case 'Sữa & Bơ sữa':
        bgColor = const Color(0xFFE0F2FE);
        break;
      case 'Trứng & Gia cầm':
        bgColor = const Color(0xFFFEF3C7);
        break;
      case 'Đồ uống & Đông lạnh':
        bgColor = const Color(0xFFE0E7FF);
        break;
      default:
        bgColor = const Color(0xFFF5F5F4);
    }

    final daysUntil = item.expiryDate == null
        ? null
        : daysBetween(today, item.expiryDate!);

    String tagText;
    Color tagBgColor;
    Color tagColor;

    if (daysUntil == null) {
      tagText = 'Chưa có hạn';
      tagBgColor = AppColors.surfaceVariant;
      tagColor = AppColors.textSecondary;
    } else if (daysUntil < 0) {
      tagText = 'Đã hết hạn';
      tagBgColor = const Color(0xFFFEE2E2);
      tagColor = AppColors.danger;
    } else if (daysUntil == 0) {
      tagText = 'Hôm nay';
      tagBgColor = const Color(0xFFFEF3E2);
      tagColor = AppColors.warning;
    } else if (daysUntil <= 3) {
      tagText = 'Còn $daysUntil ngày';
      tagBgColor = const Color(0xFFFEF3E2);
      tagColor = AppColors.warning;
    } else {
      tagText = 'Tươi · $daysUntil ngày';
      tagBgColor = AppColors.primaryContainer;
      tagColor = AppColors.primary;
    }

    String quantityText = '';
    if (item.quantity != null) {
      final qtyFormatted = item.quantity! % 1 == 0
          ? item.quantity!.toInt().toString()
          : item.quantity!.toStringAsFixed(1);
      quantityText = '$qtyFormatted ${item.unitName ?? ''}'.trim();
    } else if (item.unitName != null && item.unitName!.isNotEmpty) {
      quantityText = item.unitName!;
    } else {
      quantityText = 'Không định lượng';
    }

    return Semantics(
      button: true,
      label: 'Thực phẩm ${item.name}',
      child: Card(
        margin: EdgeInsets.zero,
        elevation: AppElevation.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress ?? onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FoodIcon(
                iconKey: item.iconKey,
                foodId: item.foodId,
                size: 56,
                backgroundColor: bgColor,
                fillParent: true,
                borderRadius: 0,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.14),
                      Colors.black.withValues(alpha: 0.42),
                    ],
                    stops: const [0.0, 0.56, 0.78, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: tagBgColor.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: tagColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tagText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tagColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black45,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      quantityText,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.94),
                        shadows: const [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
