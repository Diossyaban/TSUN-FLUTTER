import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_effects.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/widgets/brand_lockup.dart';

/// §4.1 — 2.5 s splash with a 2.3 s progress fill, then login or dashboard.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2300),
  );

  @override
  void initState() {
    super.initState();
    _progress.forward();
    _boot();
  }

  Future<void> _boot() async {
    final auth = ref.read(authControllerProvider.notifier);
    await Future.wait([
      auth.awaitRestored(),
      Future<void>.delayed(const Duration(milliseconds: 2500)),
    ]);
    if (!mounted) return;
    final loggedIn = ref.read(authControllerProvider).isAuthenticated;
    context.go(loggedIn ? '/dashboard' : '/login');
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Stack(
          children: [
            Positioned(
              top: -120,
              left: -110,
              child: RepaintBoundary(
                child: _Orb(size: 420, color: AppColors.plumAlpha(0.18)),
              ),
            ),
            Positioned(
              bottom: -140,
              right: -120,
              child: RepaintBoundary(
                child: _Orb(size: 460, color: AppColors.plumAlpha(0.22)),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 45,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(38),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0x8CFFFFFF), Color(0x26FFFFFF)],
                        ),
                        border: Border.all(color: AppColors.borderStrong),
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const BrandLockup(),
                          const SizedBox(height: 32),
                          _ProgressTrack(animation: _progress),
                          const SizedBox(height: 14),
                          Text(
                            'Preparing workspace...',
                            style: AppText.caption.copyWith(
                              fontSize: 13,
                              color: const Color(0xFF7E7882),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            '© 2026 ${AppConfig.company}',
                            textAlign: TextAlign.center,
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: const Color(0xFF8B8590),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppConfig.appVersion,
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: const Color(0xFF8B8590),
                            ),
                          ),
                        ],
                      ),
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

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 10,
        width: double.infinity,
        color: AppColors.plumAlpha(0.08),
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: animation.value.clamp(0.02, 1.0),
              child: child,
            ),
          ),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2F2131), Color(0xFF6B5570)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(
        sigmaX: AppEffects.orbSigma(70),
        sigmaY: AppEffects.orbSigma(70),
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
