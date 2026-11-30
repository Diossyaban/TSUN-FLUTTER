import 'dart:async';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../theme/app_effects.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// §4.3 offline banner driven by `connectivity_plus`.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _offline = false;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  void initState() {
    super.initState();
    try {
      final connectivity = Connectivity();
      connectivity.checkConnectivity().then(_apply).catchError((_) {});
      _sub = connectivity.onConnectivityChanged.listen(
        _apply,
        onError: (_) {},
      );
    } catch (_) {
      // plugin unavailable (tests / web without support) — stay online
    }
  }

  void _apply(List<ConnectivityResult> results) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (mounted && offline != _offline) setState(() => _offline = offline);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      alignment: Alignment.topCenter,
      child: !_offline
          ? const SizedBox(width: double.infinity)
          : ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: AppEffects.sigma(12),
                  sigmaY: AppEffects.sigma(12),
                ),
                child: Container(
                  width: double.infinity,
                  color: AppColors.plumAlpha(0.92),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Tidak ada koneksi internet. Periksa jaringan Anda.',
                          textAlign: TextAlign.center,
                          style: AppText.badge.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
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
