import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// §3.5 PillBadge — status/level/brokerage pills.
class PillBadge extends StatelessWidget {
  const PillBadge(
    this.label, {
    super.key,
    this.fill = AppColors.chipFill,
    this.textColor = AppColors.plum,
    this.fontSize = 12,
    this.padding =
        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    this.border,
  });

  final String label;
  final Color fill;
  final Color textColor;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppText.badge.copyWith(fontSize: fontSize, color: textColor),
      ),
    );
  }
}
