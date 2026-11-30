import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/pill_badge.dart';
import '../data/activity_repository.dart';
import '../domain/activity.dart';

/// §4.9 — filtered activity list (G3: only the signed-in employee).
class ActivityListPage extends ConsumerWidget {
  const ActivityListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go('/marketing'),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.plum,
                      tooltip: 'Back',
                    ),
                    const Expanded(
                      child: PageHeader(
                        title: 'Marketing Activity',
                        subtitle: 'Prospect & Pipeline Management',
                        icon: FontAwesomeIcons.chartLine,
                      ),
                    ),
                  ],
                ),
                activities.when(
                  loading: () => const _LoadingSummary(),
                  error: (error, stack) => EmptyState(
                    title: 'Gagal memuat aktivitas',
                    message: error.toString(),
                    icon: Icons.cloud_off_rounded,
                    action: _AddButton(
                      onTap: () => ref.invalidate(activitiesProvider),
                      label: 'Muat Ulang',
                    ),
                  ),
                  data: (list) => _Content(activities: list),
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

class _Content extends StatelessWidget {
  const _Content({required this.activities});

  final List<Activity> activities;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCard(total: activities.length),
        const SizedBox(height: AppSpacing.xl),
        Align(
          alignment: Alignment.centerRight,
          child: _AddButton(
            label: '+ Add Activity',
            onTap: () => context.push('/marketing/activities/new'),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (activities.isEmpty)
          EmptyState(
            title: 'No Activity Found',
            message: 'Start by creating your first marketing activity.',
            icon: FontAwesomeIcons.magnet,
          )
        else
          for (final activity in activities) ...[
            _ActivityCard(activity: activity),
            const SizedBox(height: 16),
          ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xEB2F2131), Color(0xD12F2131)],
        ),
        border: Border.all(color: AppColors.whiteAlpha(0.3)),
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
            'Total Activities',
            style: AppText.bodySmall.copyWith(
              fontSize: 14.4,
              color: AppColors.whiteAlpha(0.9),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$total',
            style: AppText.body.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, this.label = '+ Add Activity'});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xF22F2131), Color(0xD12F2131)],
            ),
            border: Border.all(color: AppColors.whiteAlpha(0.6)),
            boxShadow: [
              BoxShadow(
                color: AppColors.plumAlpha(0.24),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Text(
            label,
            style: AppText.button.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.clientProspectName,
                      style: AppText.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(activity.typeOfBusiness, style: AppText.bodySmall),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.push(
                  '/marketing/activities/${activity.id}/edit',
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.chipFill,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.plumAlpha(0.14)),
                  ),
                  child: Text(
                    'Edit',
                    style: AppText.badge.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _DetailRow(
            label: 'Class of Business',
            value: _orDash(activity.classOfBusiness),
          ),
          _DetailRow(label: 'Producer', value: _orDash(activity.producer)),
          _DetailRow(
            label: 'Business Development',
            value: _orDash(activity.businessDevelopment),
          ),
          _DetailRow(
            label: 'Estimated Premium',
            value: Formatters.amount(
              activity.curr,
              activity.estimatedPremium,
            ),
          ),
          _DetailRow(
            label: 'Brokerage',
            value: Formatters.percent(activity.percentBrokerage),
            badge: true,
          ),
          _DetailRow(
            label: 'Status',
            value: activity.status.isEmpty ? '—' : activity.status,
            badge: true,
          ),
          _DetailRow(
            label: 'Proposal Status',
            value: _orDash(activity.proposalStatus),
            badge: true,
          ),
          _DetailRow(
            label: 'Closing Possibility',
            value: Formatters.percent(activity.closingPossibility),
            badge: true,
          ),
          _DetailRow(
            label: 'Effective Date',
            value: activity.effectiveDate == null
                ? '—'
                : Formatters.date(
                    DateTime.tryParse(activity.effectiveDate!),
                  ),
          ),
          _DetailRow(
            label: 'Remark',
            value: activity.remark.isEmpty ? '—' : activity.remark,
            last: true,
          ),
        ],
      ),
    );
  }

  static String _orDash(String value) => value.trim().isEmpty ? '—' : value;
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.badge = false,
    this.last = false,
  });

  final String label;
  final String value;
  final bool badge;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: AppText.body.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: badge
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: PillBadge(
                      value,
                      fontSize: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: AppText.body.copyWith(
                      fontSize: 16,
                      color: const Color(0xFF555555),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LoadingSummary extends StatelessWidget {
  const _LoadingSummary();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: 'Memuat aktivitas...',
      icon: Icons.hourglass_bottom_rounded,
    );
  }
}
