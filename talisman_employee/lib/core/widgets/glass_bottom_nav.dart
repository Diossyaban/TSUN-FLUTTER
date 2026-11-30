import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';

enum NavTab { home, attendance, location, profile }

/// §4.15 / §5.6 GlassBottomNav — floating bar with a 62px QR action that
/// protrudes 26px above the bar.
///
/// The bar is a `RepaintBoundary`: without it the backdrop would be re-blurred
/// on every scroll frame of the page underneath.
class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({
    super.key,
    this.active,
    this.onSelect,
  });

  final NavTab? active;
  final ValueChanged<NavTab>? onSelect;

  static const Map<NavTab, String> _routes = {
    NavTab.home: '/dashboard',
    NavTab.attendance: '/attendance',
    NavTab.location: '/location',
    NavTab.profile: '/profile',
  };

  void _select(BuildContext context, NavTab tab) {
    if (onSelect != null) {
      onSelect!(tab);
      return;
    }
    if (tab == active) return;
    context.go(_routes[tab]!);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width <= 480;
    final height = compact ? 74.0 : 78.0;
    final fabSize = compact ? 58.0 : 62.0;
    final blur = AppEffects.blurEnabled;

    Widget bar = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: blur ? AppColors.navGradient : AppColors.navGradientFlat,
        border: Border.all(color: const Color(0x6BFFFFFF), width: 1),
        boxShadow: AppShadows.nav,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            label: 'Home',
            icon: FontAwesomeIcons.house,
            active: active == NavTab.home,
            compact: compact,
            onTap: () => _select(context, NavTab.home),
          ),
          _NavItem(
            label: 'Absen',
            icon: FontAwesomeIcons.clock,
            active: active == NavTab.attendance,
            compact: compact,
            onTap: () => _select(context, NavTab.attendance),
          ),
          SizedBox(width: compact ? 62 : 68),
          _NavItem(
            label: 'Lokasi',
            icon: FontAwesomeIcons.locationDot,
            active: active == NavTab.location,
            compact: compact,
            onTap: () => _select(context, NavTab.location),
          ),
          _NavItem(
            label: 'Profil',
            icon: FontAwesomeIcons.user,
            active: active == NavTab.profile,
            compact: compact,
            onTap: () => _select(context, NavTab.profile),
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

    return RepaintBoundary(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            bottom: 12 + MediaQuery.paddingOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 656),
            child: SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(34),
                    child: bar,
                  ),
                  Positioned(
                    top: -26,
                    child: _QrFab(
                      size: fabSize,
                      onTap: () => context.push('/scan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    required this.compact,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Semantics(
          button: true,
          selected: active,
          label: label,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutQuint,
              constraints: BoxConstraints(minWidth: compact ? 56 : 68),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 6 : 8,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: active
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.plumAlpha(0.45),
                          AppColors.whiteAlpha(0.22),
                        ],
                      )
                    : null,
                border: active
                    ? Border.all(color: const Color(0x75FFFFFF))
                    : null,
                boxShadow: active ? AppShadows.cardMedium : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: compact ? 18 : 20,
                    color:
                        active ? Colors.white : AppColors.whiteAlpha(0.88),
                  ),
                  SizedBox(height: compact ? 4 : 5),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (compact ? AppText.navLabelSmall : AppText.navLabel)
                        .copyWith(
                      color:
                          active ? Colors.white : AppColors.whiteAlpha(0.88),
                      fontWeight:
                          active ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QrFab extends StatelessWidget {
  const _QrFab({required this.size, required this.onTap});

  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'QR',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size + 6,
          height: size + 6,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.whiteAlpha(0.32), width: 3),
          ),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xE62F2131), Color(0xD12F2131)],
              ),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: AppShadows.fab,
            ),
            child: Icon(
              FontAwesomeIcons.qrcode,
              size: size * 0.48,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
