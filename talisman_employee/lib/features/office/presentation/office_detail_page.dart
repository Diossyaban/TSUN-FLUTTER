import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/office_repository.dart';
import 'office_page.dart' show officeIcon;

/// §4.14 — module detail. The legacy page was empty; it now lists whatever the
/// summary exposes and stays honest when there is nothing.
class OfficeDetailPage extends ConsumerWidget {
  const OfficeDetailPage({super.key, required this.module});

  final String module;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(officeDetailProvider(module));
    return Scaffold(
      body: GlassPageBody(
        maxWidth: 680,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SecondaryButton(
              label: '← Back',
              expand: false,
              height: 44,
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go('/office'),
            ),
            const SizedBox(height: AppSpacing.x5l),
            detail.when(
              loading: () => const EmptyState(
                title: 'Memuat modul...',
                icon: Icons.hourglass_bottom_rounded,
              ),
              error: (error, stack) => EmptyState(
                title: 'Modul tidak ditemukan',
                message: error.toString(),
                icon: Icons.folder_off_rounded,
              ),
              data: (data) => GlassCard(
                radius: 28,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          officeIcon(data.key),
                          size: 20,
                          color: AppColors.plum,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            data.title,
                            style: AppText.body.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (data.items.isEmpty)
                      Text(
                        'There is nothing for now',
                        style: AppText.bodySmall.copyWith(
                          color: AppColors.textSoft,
                        ),
                      )
                    else
                      for (var i = 0; i < data.items.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: i == data.items.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(
                                      color: AppColors.hairline,
                                    ),
                                  ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  data.items[i].label,
                                  style: AppText.body.copyWith(fontSize: 15),
                                ),
                              ),
                              Text(
                                '${data.items[i].count}',
                                style: AppText.badge.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
