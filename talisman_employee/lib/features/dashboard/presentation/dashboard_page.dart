import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/copilot_orb.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/section_heading.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/dashboard_providers.dart';
import '../domain/menu_item.dart';
import 'widgets/executive_menu_grid.dart';
import 'widgets/network_slider.dart';
import 'widgets/social_row.dart';
import 'widgets/user_glass_header.dart';

/// §4.3 — the most complex screen of the portal.
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  bool _booting = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _booting = false);
    });
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Logout',
      message: 'Yakin ingin keluar dari aplikasi?',
      confirmLabel: 'Logout',
    );
    if (!confirmed || !mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
  }

  void _openMenu(MenuItem item) {
    final route = item.route;
    if (route == null) {
      showAppDialog(
        context,
        title: item.menuName,
        message: 'Menu belum tersedia.',
        isError: true,
      );
      return;
    }
    if (route == '/dashboard') return;
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final menus = ref.watch(menusProvider);
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 680 ? (width - 680) / 2 + 16 : 16.0;

    ref.listen(menusProvider, (previous, next) {
      final value = next.value;
      if (value != null && value.fromFallback && mounted) {
        showGlassSnack(context, 'Menampilkan menu bawaan.');
      }
    });

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  UserGlassHeader(user: user, onLogout: _logout),
                  const OfflineBanner(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        16,
                        horizontal,
                        AppSpacing.navReserved,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _Banner(),
                              const SizedBox(height: 22.4),
                              const SectionHeading('Executive Menu'),
                              menus.when(
                                loading: () => const _MenuSkeleton(),
                                error: (error, stack) => ExecutiveMenuGrid(
                                  items: kFallbackMenus,
                                  onSelect: _openMenu,
                                ),
                                data: (result) => ExecutiveMenuGrid(
                                  items: result.items,
                                  onSelect: _openMenu,
                                ),
                              ),
                              const SizedBox(height: 25.6),
                              const SectionHeading('Our Global Networks'),
                              const NetworkSlider(),
                              const SizedBox(height: 8),
                              const SocialRow(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              CopilotOrb(link: AppConfig.copilotLink),
              const GlassBottomNav(active: NavTab.home),
              if (_booting) const Positioned.fill(child: LoadingOverlay()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.4),
        color: AppColors.glassSoft,
        border: Border.all(color: const Color(0xB8FFFFFF)),
        boxShadow: [
          BoxShadow(
            color: AppColors.plumAlpha(0.14),
            blurRadius: 36,
            spreadRadius: -10,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.8),
        child: AspectRatio(
          aspectRatio: 855 / 268,
          child: Image.asset(
            'assets/images/brand/TeAM.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stack) => ColoredBox(
              color: AppColors.plumAlpha(0.06),
              child: Center(
                child: Text(
                  'TeAM',
                  style: AppText.cardTitle.copyWith(
                    color: AppColors.plumAlpha(0.4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuSkeleton extends StatelessWidget {
  const _MenuSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.8),
        color: AppColors.glassSoft,
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Center(
        child: Text('Memuat menu...', style: AppText.bodySmall),
      ),
    );
  }
}
