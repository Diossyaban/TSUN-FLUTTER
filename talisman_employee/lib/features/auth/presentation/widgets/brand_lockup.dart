import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.logoSize = 84,
    this.subtitleColor = AppColors.textSubtle,
    this.showLogo = true,
  });

  final double logoSize;
  final Color subtitleColor;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          Container(
            width: logoSize,
            height: logoSize,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.plumAlpha(0.55),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.plumAlpha(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/brand/logo-mark.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stack) => Center(
                child: Text(
                  'T',
                  style: AppText.splashTitle.copyWith(fontSize: logoSize * 0.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text('Talisman', style: AppText.splashTitle),
        const SizedBox(height: 10),
        Text(
          'PT. Talisman Insurance Brokers',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(
            color: subtitleColor,
            height: 1.6,
          ),
        ),
        Text(
          'Employee Mobile Portal',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(
            color: subtitleColor,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
