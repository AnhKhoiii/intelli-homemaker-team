import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../../app/app_theme.dart';
import '../../../../shared/utils/app_image_cache.dart';

class FoodIcon extends StatelessWidget {
  const FoodIcon({
    super.key,
    required this.iconKey,
    this.foodId,
    this.imageBytes,
    this.size = 34,
    this.containerSize = 56,
    this.backgroundColor,
    this.fillParent = false,
    this.borderRadius = 14,
  });

  final String iconKey;
  final String? foodId;
  final Uint8List? imageBytes;
  final double size;
  final double containerSize;
  final Color? backgroundColor;
  final bool fillParent;
  final double borderRadius;

  IconData _getIconData() {
    switch (iconKey.toLowerCase()) {
      case 'milk':
        return Icons.local_drink_rounded;
      case 'egg':
        return Icons.egg_rounded;
      case 'tomato':
        return Icons.spa_rounded;
      case 'cabbage':
        return Icons.grass_rounded;
      case 'carrot':
        return Icons.eco_rounded;
      case 'ice':
        return Icons.ac_unit_rounded;
      case 'chicken':
        return Icons.restaurant_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  Color _getIconColor() {
    switch (iconKey.toLowerCase()) {
      case 'milk':
        return const Color(0xFF1976D2);
      case 'egg':
        return const Color(0xFFE65100);
      case 'tomato':
        return const Color(0xFFD32F2F);
      case 'cabbage':
        return const Color(0xFF2E7D32);
      case 'carrot':
        return const Color(0xFFF57C00);
      case 'ice':
        return const Color(0xFF0288D1);
      case 'chicken':
        return const Color(0xFF8D6E63);
      default:
        return AppColors.primary;
    }
  }

  Widget _buildFallbackIcon() {
    return Center(
      child: Icon(
        _getIconData(),
        size: size,
        color: _getIconColor(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.primaryContainer.withAlpha(128);
    final imgWidth = fillParent ? double.infinity : containerSize;
    final imgHeight = fillParent ? double.infinity : containerSize;

    Widget buildImg(Uint8List bytes) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.memory(
          bytes,
          width: imgWidth,
          height: imgHeight,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
        ),
      );
    }

    Widget content;
    if (imageBytes != null) {
      content = buildImg(imageBytes!);
    } else if (foodId != null && foodId!.isNotEmpty) {
      content = FutureBuilder<Uint8List?>(
        future: AppImageCache.getFoodItemImage(foodId),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            return buildImg(snapshot.data!);
          }
          return _buildFallbackIcon();
        },
      );
    } else {
      content = _buildFallbackIcon();
    }

    return Container(
      width: fillParent ? double.infinity : containerSize,
      height: fillParent ? double.infinity : containerSize,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: content,
    );
  }
}
