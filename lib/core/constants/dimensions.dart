import 'package:flutter/material.dart';

class AppDimensions {
  AppDimensions._();

  // Spacing tokens
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 14.0;
  static const double lg = 20.0;
  static const double xl = 28.0;
  static const double xxl = 36.0;

  // Corner Radii
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 18.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  // Apple HIG Touch Targets (Min 44x44pt)
  static const double minTouchTarget = 44.0;

  // Layout Padding
  static const EdgeInsets cardPadding = EdgeInsets.all(16.0);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: 16.0);
}
