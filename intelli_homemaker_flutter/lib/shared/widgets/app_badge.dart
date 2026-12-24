import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AppBadgeVariant {
  primary,
  success,
  warning,
  danger,
  neutral,
}

/// Reusable status badge pill for inventory status, expiry and location indicators.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.variant = AppBadgeVariant.neutral,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    this.fontSize = 13,
  });

  final String label;
  final AppBadgeVariant variant;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  Color _resolveBg() {
    if (backgroundColor != null) return backgroundColor!;
    switch (variant) {
      case AppBadgeVariant.primary:
        return AppColors.primaryContainer;
      case AppBadgeVariant.success:
        return AppColors.successContainer;
      case AppBadgeVariant.warning:
        return AppColors.warningContainer;
      case AppBadgeVariant.danger:
        return AppColors.dangerContainer;
      case AppBadgeVariant.neutral:
        return AppColors.surfaceVariant;
    }
  }

  Color _resolveText() {
    if (textColor != null) return textColor!;
    switch (variant) {
      case AppBadgeVariant.primary:
        return AppColors.onPrimaryContainer;
      case AppBadgeVariant.success:
        return AppColors.success;
      case AppBadgeVariant.warning:
        return AppColors.warning;
      case AppBadgeVariant.danger:
        return AppColors.danger;
      case AppBadgeVariant.neutral:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _resolveBg();
    final fg = _resolveText();

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
