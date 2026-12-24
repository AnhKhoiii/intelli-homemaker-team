import 'package:flutter/material.dart';

/// Shared layout and shape tokens for Intelli Homemaker.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: md);
}

abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double sheet = 24;
}

abstract final class AppElevation {
  static const double card = 2;
  static const double prominent = 4;
}

abstract final class AppTouchTarget {
  static const double min = 48;
}

abstract final class AppIconSize {
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 48;
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
}
