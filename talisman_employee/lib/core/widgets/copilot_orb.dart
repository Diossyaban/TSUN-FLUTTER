import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';

/// §4.3 Copilot orb — 74px draggable disc, opens the TeRA short link on tap
/// (not on drag).
class CopilotOrb extends StatefulWidget {
  const CopilotOrb({super.key, this.link = 'https://short.talisman.co.id/TeRA'});

  final String link;

  @override
  State<CopilotOrb> createState() => _CopilotOrbState();
}

class _CopilotOrbState extends State<CopilotOrb> {
  static const double _size = 74;

  Offset _offset = const Offset(-1, -1);
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final double right = _offset.dx < 0 ? 18 : _offset.dx;
    final double bottom = _offset.dy < 0 ? 102 + safeBottom : _offset.dy;

    return Positioned(
      right: right,
      bottom: bottom,
      child: GestureDetector(
        onPanStart: (_) => _dragging = true,
        onPanUpdate: (details) {
          final maxRight = media.width - _size - 4;
          final maxBottom = media.height - _size - 4;
          setState(() {
            final nextRight = (right - details.delta.dx).clamp(4.0, maxRight);
            final nextBottom = (bottom - details.delta.dy).clamp(4.0, maxBottom);
            _offset = Offset(nextRight, nextBottom);
          });
        },
        onPanEnd: (_) {
          Future<void>.delayed(const Duration(milliseconds: 60), () {
            if (mounted) _dragging = false;
          });
        },
        onTap: () {
          if (_dragging) return;
          launchUrl(
            Uri.parse(widget.link),
            mode: LaunchMode.externalApplication,
          );
        },
        child: Semantics(
          button: true,
          label: 'Copilot',
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xA32F2131), Color(0x332F2131)],
              ),
              border: Border.all(color: AppColors.whiteAlpha(0.45)),
              boxShadow: AppShadows.button,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/brand/copilot.png',
                  width: 32,
                  height: 32,
                  filterQuality: FilterQuality.high,
                ),
                const SizedBox(height: 2),
                Text(
                  'Copilot',
                  style: AppText.badge.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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

/// Small helper reused by the dashboard header's logout pill.
class GlassPillButton extends StatelessWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.whiteAlpha(0.82),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: AppColors.plum),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppText.badge.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.plum,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
