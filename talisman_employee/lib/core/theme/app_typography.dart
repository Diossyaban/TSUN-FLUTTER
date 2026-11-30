import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typographic scale from §3.3. Every style pins Figtree + the exact pixel
/// size/weight used by the legacy stylesheet.
abstract final class AppText {
  static const String family = 'Figtree';

  static const TextStyle splashTitle = TextStyle(
    fontFamily: family,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.plum,
  );

  static const TextStyle pageTitle = TextStyle(
    fontFamily: family,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.plum,
  );

  static const TextStyle pageTitleHistory = TextStyle(
    fontFamily: family,
    fontSize: 42,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.plum,
  );

  static const TextStyle pageTitleOffice = TextStyle(
    fontFamily: family,
    fontSize: 48,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.plum,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontFamily: family,
    fontSize: 24.3,
    fontWeight: FontWeight.w700,
    color: AppColors.plum,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: family,
    fontSize: 18.4,
    fontWeight: FontWeight.w700,
    color: AppColors.plum,
  );

  static const TextStyle weekTitle = TextStyle(
    fontFamily: family,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.plum,
  );

  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.plum,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 14.4,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static const TextStyle labelUpper = TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: AppColors.textMuted,
  );

  static const TextStyle navLabel = TextStyle(
    fontFamily: family,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: Color(0xE0FFFFFF),
  );

  static const TextStyle navLabelSmall = TextStyle(
    fontFamily: family,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: Color(0xE0FFFFFF),
  );

  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle buttonLogin = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: family,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.plum,
  );

  static const TextStyle menuLabel = TextStyle(
    fontFamily: family,
    fontSize: 12.2,
    fontWeight: FontWeight.w600,
    height: 1.32,
    color: AppColors.plum,
  );

  static const TextStyle networkTitle = TextStyle(
    fontFamily: family,
    fontSize: 13.6,
    fontWeight: FontWeight.w700,
    color: AppColors.plum,
  );

  static const TextStyle networkRating = TextStyle(
    fontFamily: family,
    fontSize: 11.8,
    fontWeight: FontWeight.w600,
    color: AppColors.plum,
  );
}
