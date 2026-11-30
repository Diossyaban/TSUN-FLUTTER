import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_record.dart';

/// §4.7 — current month, grouped by ISO week, plus the CSV export.
class AttendanceHistoryPage extends ConsumerStatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  ConsumerState<AttendanceHistoryPage> createState() =>
      _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState
    extends ConsumerState<AttendanceHistoryPage> {
  late final DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  bool _exporting = false;

  AttendanceQuery get _query => (month: _month.month, year: _month.year);

  Future<void> _download() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final csv = await ref
          .read(attendanceRepositoryProvider)
          .exportCsv(month: _month.month, year: _month.year);
      final name =
          'absen_${DateFormat('yyyy_MM').format(_month)}';
      await FileSaver.instance.saveFile(
        name: name,
        bytes: Uint8List.fromList(csv.codeUnits),
        ext: 'csv',
        mimeType: MimeType.csv,
      );
      if (!mounted) return;
      showGlassSnack(context, 'CSV berhasil disimpan.');
    } catch (_) {
      if (!mounted) return;
      await showAppDialog(
        context,
        title: 'Gagal',
        message: 'Tidak bisa mengunduh CSV.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(attendanceHistoryProvider(_query));
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            padding: const EdgeInsets.fromLTRB(
              18,
              24,
              18,
              AppSpacing.navReserved,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Riwayat Absen Bulan ${Formatters.monthYear(_month)}',
                  textAlign: TextAlign.center,
                  style: AppText.pageTitleHistory.copyWith(height: 1.2),
                ),
                const SizedBox(height: 20),
                Center(
                  child: _DownloadButton(
                    busy: _exporting,
                    onTap: _download,
                  ),
                ),
                const SizedBox(height: 24),
                history.when(
                  loading: () => const _HistorySkeleton(),
                  error: (error, stack) => EmptyState(
                    title: 'Gagal memuat riwayat',
                    message: error.toString(),
                    icon: Icons.cloud_off_rounded,
                    action: _DownloadButton(
                      busy: false,
                      onTap: () =>
                          ref.invalidate(attendanceHistoryProvider(_query)),
                      label: 'Muat Ulang',
                    ),
                  ),
                  data: (records) => _HistoryList(records: records),
                ),
              ],
            ),
          ),
          const GlassBottomNav(active: NavTab.attendance),
        ],
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({
    required this.busy,
    required this.onTap,
    this.label = '⬇ Download Bulan Ini',
  });

  final bool busy;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xF22F2131), Color(0xD12F2131)],
            ),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.plumAlpha(0.24),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  label,
                  style: AppText.button.copyWith(color: Colors.white),
                ),
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const EmptyState(
        title: 'Tidak ada data absen bulan ini.',
        icon: Icons.event_busy_rounded,
      );
    }
    final grouped = <int, List<AttendanceRecord>>{};
    for (final record in records) {
      grouped.putIfAbsent(record.isoWeek, () => []).add(record);
    }
    final weeks = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final week in weeks) ...[
          _WeekCard(week: week, records: grouped[week]!),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.week, required this.records});

  final int week;
  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final sorted = [...records]
      ..sort((a, b) => b.waktu.compareTo(a.waktu));
    return GlassCard(
      radius: 28,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.hairline),
              ),
            ),
            child: Text('Minggu ke-$week', style: AppText.weekTitle),
          ),
          for (final record in sorted)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.status,
                          style: AppText.body.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          Formatters.dateTime(record.waktu),
                          style: AppText.caption.copyWith(fontSize: 12),
                        ),
                        if (record.keterangan.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            record.keterangan,
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    Formatters.timeHm(record.waktu),
                    style: AppText.badge.copyWith(
                      fontWeight: FontWeight.w700,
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

class _HistorySkeleton extends StatelessWidget {
  const _HistorySkeleton();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: 'Memuat riwayat...',
      icon: Icons.hourglass_bottom_rounded,
    );
  }
}
