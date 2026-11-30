import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Shadows from §3.4. CSS allows spreadRadius, Flutter needs a negative blur
/// adjustment only when the value is negative — those are mapped 1:1.
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x1F2F2131),
      blurRadius: 50,
      offset: Offset(0, 25),
    ),
  ];

  static const List<BoxShadow> cardMedium = [
    BoxShadow(
      color: Color(0x1C2F2131),
      blurRadius: 40,
      spreadRadius: -10,
      offset: Offset(0, 18),
    ),
  ];

  static const List<BoxShadow> nav = [
    BoxShadow(
      color: Color(0x5C2F2131),
      blurRadius: 44,
      spreadRadius: -6,
      offset: Offset(0, 20),
    ),
  ];

  static const List<BoxShadow> fab = [
    BoxShadow(
      color: Color(0x732F2131),
      blurRadius: 26,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x2E2F2131),
      blurRadius: 26,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> pedestal = [
    BoxShadow(
      color: Color(0x3D2F2131),
      blurRadius: 18,
      spreadRadius: -6,
      offset: Offset(0, 8),
    ),
  ];

  static List<BoxShadow> plumFade(double alpha) => [
    BoxShadow(
      color: AppColors.plumAlpha(alpha),
      blurRadius: 30,
      offset: const Offset(0, 14),
    ),
  ];
}
