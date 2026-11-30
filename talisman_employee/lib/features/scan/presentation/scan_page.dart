import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/presentation/auth_controller.dart';

/// §4.4 — camera preview, 250×250 scan window, result card.
///
/// G1: `verify_qr.php` was still a comment, so [onVerified] is a hook that
/// degrades gracefully when `POST /qr/verify` answers 404.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  late final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    formats: const [BarcodeFormat.qrCode],
  );

  String? _result;
  String? _error;
  bool _verifiedMessageVisible = false;
  String? _verifiedMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final raw = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .whereType<String>()
        .firstWhere((value) => value.trim().isNotEmpty, orElse: () => '');
    if (raw.isEmpty) return;
    await _controller.stop();
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    setState(() {
      _result = raw;
      _verifiedMessage = null;
      _verifiedMessageVisible = false;
    });
    await _verify(raw);
  }

  /// G1 hook — the endpoint does not exist yet, so a 404 simply means "show
  /// the raw payload".
  Future<void> _verify(String code) async {
    try {
      final response =
          await ref.read(apiClientProvider).post('/qr/verify', body: {'code': code});
      final data = response['data'];
      final message = data is Map ? data['message']?.toString() : null;
      if (mounted) {
        setState(() {
          _verifiedMessage = message ?? 'QR berhasil diverifikasi.';
          _verifiedMessageVisible = true;
        });
      }
    } on ApiException {
      if (mounted) setState(() => _verifiedMessageVisible = false);
    } catch (_) {
      if (mounted) setState(() => _verifiedMessageVisible = false);
    }
  }

  Future<void> _rescan() async {
    setState(() {
      _result = null;
      _error = null;
      _verifiedMessage = null;
      _verifiedMessageVisible = false;
    });
    try {
      await _controller.start();
    } catch (_) {
      if (mounted) setState(() => _error = 'Camera access failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(
                  title: 'QR Scanner',
                  subtitle: 'Scan Attendance QR Code',
                  icon: FontAwesomeIcons.qrcode,
                ),
                GlassCard(
                  radius: 32,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _ScanFrame(
                        controller: _controller,
                        onDetect: _onDetect,
                        error: _error,
                        onRetry: _rescan,
                      ),
                      const SizedBox(height: 18),
                      _ResultCard(
                        value: _result,
                        verifiedMessage:
                            _verifiedMessageVisible ? _verifiedMessage : null,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: 'Rescan',
                              icon: FontAwesomeIcons.rotate,
                              onPressed: _rescan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PrimaryButton(
                              label: 'Back',
                              icon: FontAwesomeIcons.arrowLeft,
                              height: 52,
                              radius: 18,
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/dashboard');
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const GlassBottomNav(active: null),
        ],
      ),
    );
  }
}

class _ScanFrame extends StatelessWidget {
  const _ScanFrame({
    required this.controller,
    required this.onDetect,
    required this.error,
    required this.onRetry,
  });

  final MobileScannerController controller;
  final ValueChanged<BarcodeCapture> onDetect;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.whiteAlpha(0.35),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 250,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: AppColors.plumAlpha(0.06),
                child: error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            error!,
                            textAlign: TextAlign.center,
                            style: AppText.bodySmall,
                          ),
                        ),
                      )
                    : MobileScanner(
                        controller: controller,
                        fit: BoxFit.cover,
                        onDetect: onDetect,
                        errorBuilder: (context, error, child) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Camera access failed',
                                  textAlign: TextAlign.center,
                                  style: AppText.bodySmall,
                                ),
                                const SizedBox(height: 10),
                                TextButton(
                                  onPressed: onRetry,
                                  child: Text(
                                    'Coba Lagi',
                                    style: AppText.badge.copyWith(
                                      color: AppColors.plum,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
              IgnorePointer(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = [250.0, constraints.maxWidth, constraints.maxHeight]
                        .reduce((a, b) => a < b ? a : b);
                    return Center(
                      child: SizedBox(
                        width: side,
                        height: side,
                        child: CustomPaint(painter: _ScanCornersPainter()),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const length = 28.0;
    final radius = 18.0;
    final corners = <Offset>[
      const Offset(0, 0),
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    for (final corner in corners) {
      final dx = corner.dx == 0 ? 1.0 : -1.0;
      final dy = corner.dy == 0 ? 1.0 : -1.0;
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + dx * length, corner.dy + dy * radius)
          ..lineTo(corner.dx + dx * radius, corner.dy + dy * radius)
          ..lineTo(corner.dx + dx * radius, corner.dy + dy * length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.value, this.verifiedMessage});

  final String? value;
  final String? verifiedMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.whiteAlpha(0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xCCFFFFFF)),
        boxShadow: AppShadows.cardMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SCAN RESULT',
            style: AppText.labelUpper.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            value ?? 'Waiting for QR code...',
            style: AppText.body.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: value == null ? AppColors.textSecondary : AppColors.plum,
            ),
          ),
          if (verifiedMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              verifiedMessage!,
              style: AppText.bodySmall.copyWith(
                color: AppColors.plum,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
