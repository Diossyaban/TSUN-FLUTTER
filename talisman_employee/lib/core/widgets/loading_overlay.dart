import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_typography.dart';
import 'app_spinner.dart';

/// §4.3 first-paint overlay: full white screen + spinner, removed by
/// `addPostFrameCallback`.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, this.visible = true});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        child: ColoredBox(
          color: Colors.white,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppSpinner(),
                const SizedBox(height: 18),
                Text(
                  'Loading...',
                  style: AppText.bodySmall.copyWith(
                    color: AppColors.textSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal progress used while an asynchronous action runs (login, save…).
class BlockingProgress extends StatelessWidget {
  const BlockingProgress({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppEffects.sigma(6),
          sigmaY: AppEffects.sigma(6),
        ),
        child: ColoredBox(
          color: AppColors.whiteAlpha(0.55),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppSpinner(),
                if (message != null) ...[
                  const SizedBox(height: 14),
                  Text(message!, style: AppText.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
