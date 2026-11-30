import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/dashboard_repository.dart';

/// §4.3 "Connect with Us" — three 46×46 glass buttons.
class SocialRow extends StatelessWidget {
  const SocialRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21.6),
        color: AppColors.glassSoft,
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: AppColors.plumAlpha(0.10),
            blurRadius: 32,
            spreadRadius: -8,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Connect with Us',
            style: AppText.cardTitle.copyWith(fontSize: 21.6),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final link in kSocialLinks) _SocialButton(link: link),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.link});

  final SocialLink link;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: link.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => launchUrl(
          Uri.parse(link.url),
          mode: LaunchMode.externalApplication,
        ),
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.whiteAlpha(0.62),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.whiteAlpha(0.88)),
            boxShadow: [
              BoxShadow(
                color: AppColors.plumAlpha(0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Image.asset(
            link.asset,
            width: 28,
            height: 28,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stack) => Icon(
              Icons.public,
              size: 26,
              color: AppColors.plumAlpha(0.7),
            ),
          ),
        ),
      ),
    );
  }
}
