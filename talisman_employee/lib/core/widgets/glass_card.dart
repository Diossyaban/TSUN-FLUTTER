import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_shadows.dart';

/// Liquid-glass surface (§3.5 / §5.5).
///
/// Shadow sits outside the clip, gradient inside, then a 1px top white
/// gradient fakes the CSS `inset 0 1px 1px rgba(255,255,255,.9)` that
/// Flutter's `BoxShadow` cannot express.
///
/// `BackdropFilter` is only mounted when [AppEffects.blurEnabled] is on; the
/// default path uses a slightly more opaque gradient instead, which is what
/// keeps long lists smooth on mid-range Android devices.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.radius = 30,
    this.blurSigma = 22,
    this.shadows,
    this.gradient,
    this.borderColor = AppColors.borderStrong,
    this.width,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blurSigma;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;
  final Color borderColor;
  final double? width;
  final EdgeInsetsGeometry? margin;

  static const LinearGradient _blurredGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.glassTop, AppColors.glassBottom],
  );

  static const LinearGradient _flatGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xA6FFFFFF), Color(0x3DFFFFFF)],
  );

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final sigma = AppEffects.sigma(blurSigma);

    Widget surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: gradient ?? (sigma > 0 ? _blurredGradient : _flatGradient),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );

    if (sigma > 0) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: surface,
      );
    }

    return Container(
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: shadows ?? AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            surface,
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: r,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.06],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saturated variant used by the navigation bar and the sticky dashboard
/// header (`blur(26px) saturate(230%)`).
class SaturateFilter extends StatelessWidget {
  const SaturateFilter({
    super.key,
    required this.child,
    this.saturation = 1.3,
  });

  final Widget child;
  final double saturation;

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(_saturationMatrix(saturation)),
      child: child,
    );
  }

  static List<double> _saturationMatrix(double s) {
    const lumR = 0.213;
    const lumG = 0.715;
    const lumB = 0.072;
    final sr = (1 - s) * lumR;
    final sg = (1 - s) * lumG;
    final sb = (1 - s) * lumB;
    return <double>[
      sr + s, sg, sb, 0, 0, //
      sr, sg + s, sb, 0, 0, //
      sr, sg, sb + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }
}
