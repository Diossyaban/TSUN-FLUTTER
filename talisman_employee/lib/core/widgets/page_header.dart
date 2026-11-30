import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';

/// §3.5 PageHeader — title + subtitle on the left, 58x58 plum pedestal on the
/// right holding a single white glyph.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.iconWidget,
    this.titleStyle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final Widget? iconWidget;
  final TextStyle? titleStyle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle ?? AppText.pageTitle),
                const SizedBox(height: 4),
                Text(subtitle, style: AppText.subtitle),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (trailing == null && (icon != null || iconWidget != null))
            Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.plum, Color(0xFF4A354C)],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: AppShadows.button,
              ),
              child: iconWidget ??
                  Icon(icon, color: Colors.white, size: 22),
            ),
        ],
      ),
    );
  }
}
