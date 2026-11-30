import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../data/selfie_camera.dart';

/// 4:3 front-camera preview with the 20px radius frame used by both
/// attendance screens.
class SelfiePreview extends StatelessWidget {
  const SelfiePreview({
    super.key,
    required this.controller,
    this.onRetry,
  });

  final SelfieCameraController controller;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * 4 / 3;
        return Container(
          height: height.clamp(180.0, 420.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.plumAlpha(0.08)),
            boxShadow: AppShadows.cardMedium,
            color: AppColors.plumAlpha(0.05),
          ),
          clipBehavior: Clip.antiAlias,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              if (controller.isReady) {
                return CameraPreview(controller.camera!);
              }
              return Center(
                child: controller.initializing
                    ? const AppSpinner(size: 34)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.error ?? 'Kamera belum siap',
                            style: AppText.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          if (onRetry != null) ...[
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: onRetry,
                              child: Text(
                                'Coba Lagi',
                                style: AppText.button.copyWith(
                                  color: AppColors.plum,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              );
            },
          ),
        );
      },
    );
  }
}
