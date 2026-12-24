import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Reusable section title with color indicator bar.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.color = AppColors.primary,
    this.indicatorWidth = 4,
    this.indicatorHeight = 18,
    this.fontSize = 14.5,
  });

  final String title;
  final Color color;
  final double indicatorWidth;
  final double indicatorHeight;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: indicatorWidth,
          height: indicatorHeight,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(indicatorWidth / 2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: color,
          ),
        ),
      ],
    );
  }
}
