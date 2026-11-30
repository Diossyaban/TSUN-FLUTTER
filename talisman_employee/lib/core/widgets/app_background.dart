import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Exact port of the four `radial-gradient` layers from §3.2.
///
/// CSS radii are relative to the *farthest corner*, which is why a stack of
/// `RadialGradient`s is not equivalent — the painter computes the real
/// farthest-corner distance for each orb.
///
/// The previous version layered two extra `ImageFiltered` orbs on top; they
/// duplicated these same gradients at 44px sigma and cost a full-screen GPU
/// pass on every frame, so they were removed. The painter is wrapped in a
/// `RepaintBoundary` and never repaints on scroll.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _CssRadialBackgroundPainter()),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _CssRadialBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    void radial(Alignment align, double alpha, double stop) {
      final center = align.alongSize(size);
      final farthest = <Offset>[
        Offset.zero,
        Offset(size.width, 0),
        Offset(0, size.height),
        Offset(size.width, size.height),
      ].map((p) => (p - center).distance).reduce((a, b) => a > b ? a : b);

      final paint = Paint()
        ..shader = ui.Gradient.radial(
          center,
          farthest * stop,
          [
            AppColors.plumAlpha(alpha),
            AppColors.plumAlpha(0),
          ],
          const [0.0, 1.0],
        );
      canvas.drawRect(rect, paint);
    }

    radial(const Alignment(0.72, -0.90), 0.22, 0.38);
    radial(const Alignment(-0.72, -0.68), 0.14, 0.36);
    radial(const Alignment(-0.64, 0.16), 0.14, 0.44);
    radial(const Alignment(0.64, 0.76), 0.24, 0.42);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Shared page canvas: background + safe area + optional bottom-nav room.
class GlassPageBody extends StatelessWidget {
  const GlassPageBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.pagePadding,
      AppSpacing.pagePadding,
      AppSpacing.pagePadding,
      AppSpacing.navReserved,
    ),
    this.scrollable = true,
    this.maxWidth = 680,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool scrollable;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: scrollable
                ? SingleChildScrollView(
                    padding: padding,
                    child: child,
                  )
                : Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
