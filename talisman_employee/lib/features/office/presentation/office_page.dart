import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../data/office_repository.dart';
import '../domain/office_module.dart';

IconData officeIcon(String key) {
  switch (key) {
    case 'letter':
      return FontAwesomeIcons.fileLines;
    case 'form':
      return FontAwesomeIcons.layerGroup;
    case 'booking':
      return FontAwesomeIcons.calendarCheck;
    case 'delivery':
      return FontAwesomeIcons.box;
    case 'library':
      return FontAwesomeIcons.bookOpen;
    default:
      return FontAwesomeIcons.building;
  }
}

/// §4.13 — five boards fed by the static table.
class OfficePage extends ConsumerWidget {
  const OfficePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(officeSummaryProvider);
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'T-Office',
                  textAlign: TextAlign.center,
                  style: AppText.pageTitleOffice,
                ),
                const SizedBox(height: 8),
                Text(
                  'Centralized office administration',
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: const Color(0xFF6B6670)),
                ),
                const SizedBox(height: 26),
                summary.when(
                  loading: () => const EmptyState(
                    title: 'Memuat T-Office...',
                    icon: Icons.hourglass_bottom_rounded,
                  ),
                  error: (error, stack) => EmptyState(
                    title: 'Gagal memuat T-Office',
                    message: error.toString(),
                    icon: Icons.cloud_off_rounded,
                    action: TextButton(
                      onPressed: () => ref.invalidate(officeSummaryProvider),
                      child: Text(
                        'Muat Ulang',
                        style: AppText.button.copyWith(color: AppColors.plum),
                      ),
                    ),
                  ),
                  data: (modules) => LayoutBuilder(
                    builder: (context, constraints) {
                      final twoColumns = constraints.maxWidth >= 760;
                      const gap = 20.0;
                      final width = twoColumns
                          ? (constraints.maxWidth - gap) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final module in modules)
                            SizedBox(
                              width: width,
                              child: _OfficeBoard(module: module),
                            ),
                        ],
                      );
                    },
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

class _OfficeBoard extends StatelessWidget {
  const _OfficeBoard({required this.module});

  final OfficeModule module;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 28,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xF22F2131), Color(0xD92F2131)],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                Icon(officeIcon(module.key), color: Colors.white, size: 17),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    module.title,
                    style: AppText.body.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${module.count}',
                    style: AppText.badge.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.plum,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (module.items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'There is nothing for now',
                      style: AppText.bodySmall.copyWith(
                        color: AppColors.textSoft,
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < module.items.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: i == module.items.length - 1
                            ? null
                            : const Border(
                                bottom: BorderSide(color: AppColors.hairline),
                              ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              module.items[i].label,
                              style: AppText.body.copyWith(fontSize: 15),
                            ),
                          ),
                          Text(
                            '${module.items[i].count}',
                            style: AppText.badge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 44,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => context.push('/office/${module.key}'),
                      borderRadius: BorderRadius.circular(18),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xEB2F2131), Color(0xCC2F2131)],
                          ),
                          border: Border.all(
                            color: AppColors.whiteAlpha(0.4),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'View Details',
                            style: AppText.button.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
