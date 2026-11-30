import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../auth/presentation/auth_controller.dart';

class _MarketingEntry {
  const _MarketingEntry({
    required this.label,
    required this.icon,
    this.route,
  });

  final String label;
  final IconData icon;
  final String? route;
}

const List<_MarketingEntry> _entries = [
  _MarketingEntry(
    label: 'Aktivitas',
    icon: FontAwesomeIcons.magnet,
    route: '/marketing/activities',
  ),
  _MarketingEntry(
    label: 'Absensi',
    icon: FontAwesomeIcons.envelopeOpenText,
    route: '/attendance/marketing',
  ),
  _MarketingEntry(
    label: 'Riwayat',
    icon: FontAwesomeIcons.clockRotateLeft,
    route: '/attendance/history',
  ),
  // G4 — content_management.php / analytics.php / budgeting.php do not exist.
  _MarketingEntry(label: 'Konten', icon: FontAwesomeIcons.fileLines),
  _MarketingEntry(label: 'Analytics', icon: FontAwesomeIcons.chartLine),
  _MarketingEntry(label: 'Budgeting', icon: FontAwesomeIcons.wallet),
];

/// §4.8 — e-Marketing workspace.
class MarketingPage extends ConsumerWidget {
  const MarketingPage({super.key});

  void _onTap(BuildContext context, _MarketingEntry entry) {
    if (entry.route == null) {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => _ComingSoonSheet(label: entry.label),
      );
      return;
    }
    context.push(entry.route!);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(
                  title: 'e-Marketing',
                  subtitle: 'Marketing Workspace',
                  icon: FontAwesomeIcons.bullhorn,
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xEB2F2131), Color(0xD12F2131)],
                    ),
                    border: Border.all(color: AppColors.whiteAlpha(0.32)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.plumAlpha(0.28),
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back',
                        style: AppText.body.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.fullname ?? 'Employee',
                        style: AppText.body.copyWith(
                          fontSize: 19.2,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                GlassCard(
                  radius: 30,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Marketing Applications', style: AppText.cardTitle),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final columns = width < 320 ? 2 : (width / 150).floor().clamp(2, 3);
                          final spacing = 18.0;
                          final itemWidth =
                              (width - spacing * (columns - 1)) / columns;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final entry in _entries)
                                SizedBox(
                                  width: itemWidth,
                                  child: _AppTile(
                                    entry: entry,
                                    onTap: () => _onTap(context, entry),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const GlassBottomNav(),
        ],
      ),
    );
  }
}

class _AppTile extends StatefulWidget {
  const _AppTile({required this.entry, required this.onTap});

  final _MarketingEntry entry;
  final VoidCallback onTap;

  @override
  State<_AppTile> createState() => _AppTileState();
}

class _AppTileState extends State<_AppTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isGap = widget.entry.route == null;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutQuint,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xBFFFFFFF), Color(0x73FFFFFF)],
            ),
            border: Border.all(color: AppColors.borderStrong),
            boxShadow: [
              BoxShadow(
                color: AppColors.plumAlpha(0.10),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Opacity(
                opacity: isGap ? 0.55 : 1,
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xF22F2131), Color(0xD12F2131)],
                    ),
                    border: Border.all(color: AppColors.whiteAlpha(0.5)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.plumAlpha(0.26),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.entry.icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.entry.label,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(
                  fontSize: 14.7,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonSheet extends StatelessWidget {
  const _ComingSoonSheet({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.plumAlpha(0.16),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 20),
          Text(label, style: AppText.cardTitle),
          const SizedBox(height: 8),
          Text(
            'Coming soon',
            textAlign: TextAlign.center,
            style: AppText.bodySmall,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.glassFill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.borderStrong),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Tutup',
                style: AppText.button.copyWith(color: AppColors.plum),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
