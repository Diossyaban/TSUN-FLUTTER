import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/domain/app_user.dart';

/// §4.3 sticky header replacing `header.php` with the plum glass treatment.
class UserGlassHeader extends StatelessWidget {
  const UserGlassHeader({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final AppUser? user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final name = (user?.fullname ?? '').isEmpty
        ? 'Employee'
        : user!.fullname.split(' ').first;
    final blur = AppEffects.blurEnabled;
    Widget bar = Container(
      decoration: BoxDecoration(
        gradient:
            blur ? AppColors.headerGradient : AppColors.headerGradientFlat,
        border: Border(
          bottom: BorderSide(
            color: AppColors.whiteAlpha(0.38),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.plumAlpha(0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: AppColors.whiteAlpha(0.65),
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  user?.initials ?? '?',
                  style: AppText.badge.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Welcome back',
                      style: AppText.badge.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.whiteAlpha(0.75),
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.badge.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onLogout,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.whiteAlpha(0.82),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.plumAlpha(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        size: 12,
                        color: AppColors.plum,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Logout',
                        style: AppText.badge.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );

    if (blur) {
      bar = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: bar,
      );
    }

    return RepaintBoundary(child: ClipRect(child: bar));
  }
}
