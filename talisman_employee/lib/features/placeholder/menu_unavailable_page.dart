import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/primary_button.dart';

/// G8 fallback — a menu entry that resolves to a page which does not exist
/// must never produce a 404.
class MenuUnavailablePage extends StatelessWidget {
  const MenuUnavailablePage({
    super.key,
    required this.menuName,
    this.isRouteError = false,
  });

  final String menuName;
  final bool isRouteError;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            maxWidth: 520,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  menuName,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  isRouteError ? 'Halaman tidak ditemukan' : 'Menu belum tersedia',
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall,
                ),
                const SizedBox(height: AppSpacing.x5l),
                EmptyState(
                  title: 'Menu belum tersedia',
                  message:
                      'Fitur ini belum dapat dibuka dari aplikasi mobile. Silakan gunakan portal web untuk sementara.',
                  icon: Icons.construction_rounded,
                  action: PrimaryButton(
                    label: 'Kembali ke Dashboard',
                    height: 50,
                    expand: false,
                    onPressed: () => context.go('/dashboard'),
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
