import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/pill_badge.dart';
import '../data/profile_repository.dart';
import '../domain/profile_data.dart';

/// §4.11 — profile plus the four-table approval hierarchy query.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(
                  title: 'My Profile',
                  subtitle: 'Employee Information',
                  icon: FontAwesomeIcons.user,
                ),
                profile.when(
                  loading: () => const EmptyState(
                    title: 'Memuat profil...',
                    icon: Icons.hourglass_bottom_rounded,
                  ),
                  error: (error, stack) => EmptyState(
                    title: 'Gagal memuat profil',
                    message: error.toString(),
                    icon: Icons.cloud_off_rounded,
                  ),
                  data: (data) => data == null
                      ? const EmptyState(
                          title: 'Profil tidak tersedia',
                          icon: FontAwesomeIcons.user,
                        )
                      : _ProfileBody(profile: data),
                ),
              ],
            ),
          ),
          const GlassBottomNav(active: NavTab.profile),
        ],
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile});

  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(profile.fullname);
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xF22F2131), Color(0xD12F2131)],
                ),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.plumAlpha(0.28),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Text(
                initials,
                style: AppText.body.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            profile.fullname,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(
              fontSize: 23.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.email,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          _InfoCard(label: 'USERNAME', value: profile.username),
          const SizedBox(height: 12),
          _InfoCard(label: 'EMPLOYEE ID', value: profile.employeeId ?? '—'),
          const SizedBox(height: 12),
          _InfoCard(label: 'DIVISION', value: profile.division ?? '—'),
          if (profile.managers.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text('Approval Hierarchy', style: AppText.cardTitle),
            const SizedBox(height: 12),
            for (final manager in profile.managers) ...[
              _ManagerCard(manager: manager),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xBFFFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppText.labelUpper.copyWith(
              fontSize: 12,
              letterSpacing: 0.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.body.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManagerCard extends StatelessWidget {
  const _ManagerCard({required this.manager});

  final ManagerLevel manager;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.whiteAlpha(0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  manager.fullname,
                  style: AppText.body.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  manager.email,
                  style: AppText.bodySmall.copyWith(fontSize: 14.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (manager.level.isNotEmpty) PillBadge(manager.level),
        ],
      ),
    );
  }
}
