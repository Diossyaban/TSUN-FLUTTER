import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/dashboard_repository.dart';

/// §4.3 Global Networks horizontal snap slider.
class NetworkSlider extends StatelessWidget {
  const NetworkSlider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 16),
        physics: const BouncingScrollPhysics(),
        itemCount: kGlobalNetworks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) =>
            _NetworkCard(partner: kGlobalNetworks[index]),
      ),
    );
  }
}

class _NetworkCard extends StatelessWidget {
  const _NetworkCard({required this.partner});

  final NetworkPartner partner;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 152,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x94FFFFFF), Color(0x52FFFFFF)],
        ),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: AppColors.plumAlpha(0.11),
            blurRadius: 28,
            spreadRadius: -8,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 44,
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.whiteAlpha(0.90),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.plumAlpha(0.06)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.plumAlpha(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: partner.asset == null
                ? Text(
                    partner.name
                        .split(' ')
                        .where((w) => w.isNotEmpty)
                        .take(3)
                        .map((w) => w[0])
                        .join(),
                    style: AppText.networkTitle.copyWith(fontSize: 14),
                  )
                : Image.asset(
                    partner.asset!,
                    height: 28,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stack) => Text(
                      partner.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.networkTitle.copyWith(fontSize: 10),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              partner.name,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppText.networkTitle.copyWith(height: 1.25),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.chipFill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.plumAlpha(0.20)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  FontAwesomeIcons.solidStar,
                  size: 8,
                  color: AppColors.plum,
                ),
                const SizedBox(width: 4),
                if (partner.rating.isNotEmpty)
                  Text(partner.rating, style: AppText.networkRating),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
