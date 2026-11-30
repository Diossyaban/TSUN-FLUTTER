import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// §3.5 SectionHeading — 24.3/700 text followed by a 1px fading rule that
/// fills the remaining width.
class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.title, {
    super.key,
    this.trailing,
    this.padding = const EdgeInsets.only(bottom: 16),
  });

  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Text(title, style: AppText.sectionHeading),
          const SizedBox(width: 14),
          if (trailing == null)
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 6),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairline,
                ),
              ),
            ),
          if (trailing != null) ...[
            const Spacer(),
            trailing!,
          ],
        ],
      ),
    );
  }
}
