import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../core/utils/location_service.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/input_glass.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/attendance_repository.dart';
import '../data/selfie_camera.dart';
import 'widgets/selfie_preview.dart';

/// §4.6 — same flow as `/attendance`, plus an explicit WIB time field.
/// The legacy screen was still blue (`#0d47a1`) and had no navigation, so it
/// is normalised onto the plum design system.
class MarketingAttendancePage extends ConsumerStatefulWidget {
  const MarketingAttendancePage({super.key});

  @override
  ConsumerState<MarketingAttendancePage> createState() =>
      _MarketingAttendancePageState();
}

class _MarketingAttendancePageState
    extends ConsumerState<MarketingAttendancePage> {
  final _keterangan = TextEditingController();
  final _camera = SelfieCameraController();
  Position? _position;
  String? _locationError;
  bool _locating = true;
  bool _busy = false;
  late TimeOfDay _time = _currentWibTime();

  static TimeOfDay _currentWibTime() {
    final wib = DateTime.now().toUtc().add(const Duration(hours: 7));
    return TimeOfDay(hour: wib.hour, minute: wib.minute);
  }

  @override
  void initState() {
    super.initState();
    _camera.initialize();
    _locate();
  }

  @override
  void dispose() {
    _camera.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      final position = await LocationService.current();
      if (!mounted) return;
      setState(() {
        _position = position;
        _locating = false;
      });
    } on LocationFailure catch (error) {
      if (!mounted) return;
      setState(() {
        _locationError = error.message;
        _locating = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locationError = 'Tidak bisa mengambil lokasi';
        _locating = false;
      });
    }
  }

  double? get _distanceMeters {
    final position = _position;
    if (position == null) return null;
    return Geo.distanceBetween(
      position.latitude,
      position.longitude,
      AppConfig.officeLat,
      AppConfig.officeLng,
    );
  }

  bool get _insideFence {
    final distance = _distanceMeters;
    return distance != null && distance <= AppConfig.geofenceMeters;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Jam Absen (WIB)',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          timePickerTheme: TimePickerThemeData(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  String get _timeLabel {
    final hour = _time.hour.toString().padLeft(2, '0');
    final minute = _time.minute.toString().padLeft(2, '0');
    return '$hour:$minute WIB';
  }

  Future<void> _submit() async {
    if (_busy || !_insideFence) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final foto = await _camera.captureDataUrl();
    if (!mounted) return;
    if (foto == null) {
      setState(() => _busy = false);
      await showAppDialog(
        context,
        title: 'Gagal',
        message: 'Tidak bisa mengakses kamera',
        isError: true,
      );
      return;
    }
    final hm =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    try {
      final message = await ref
          .read(attendanceRepositoryProvider)
          .submitMarketingAttendance(
            lat: _position!.latitude,
            lng: _position!.longitude,
            waktuHm: hm,
            keterangan: _keterangan.text.trim(),
            fotoDataUrl: foto,
          );
      if (!mounted) return;
      setState(() => _busy = false);
      await showAppDialog(context, title: 'Sukses', message: message);
      if (!mounted) return;
      context.go('/dashboard');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showAppDialog(
        context,
        title: 'Gagal',
        message: error.message,
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showAppDialog(
        context,
        title: 'Gagal',
        message: 'Absen gagal dikirim.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final distance = _distanceMeters;
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            maxWidth: 620,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(
                  title: 'Absen Marketing',
                  subtitle: 'Selfie, jam absen, dan lokasi kantor',
                  icon: FontAwesomeIcons.envelopeOpenText,
                ),
                GlassCard(
                  radius: 28,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SelfiePreview(
                        controller: _camera,
                        onRetry: () => _camera.initialize(),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _statusLine(distance),
                      const SizedBox(height: AppSpacing.xl),
                      GestureDetector(
                        onTap: _pickTime,
                        child: Container(
                          height: 58,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: AppColors.whiteAlpha(0.65),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0x1A2F2131)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                FontAwesomeIcons.clock,
                                size: 18,
                                color: Color(0xFF857D8B),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  _timeLabel,
                                  style: AppText.body
                                      .copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                              Text(
                                'Jam Absen (WIB)',
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextAreaGlass(
                        controller: _keterangan,
                        hint: 'Keterangan singkat (opsional)',
                        minHeight: 90,
                        maxLines: 4,
                      ),
                      const SizedBox(height: AppSpacing.x3l),
                      PrimaryButton(
                        label: 'Absen Sekarang',
                        height: 54,
                        radius: 20,
                        loading: _busy,
                        enabled: _insideFence,
                        textStyle: AppText.button.copyWith(fontSize: 15),
                        onPressed: _submit,
                      ),
                      if (!_insideFence && distance != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Anda berada ${Formatters.distance(distance)} dari kantor. Maksimal 100 m.',
                          textAlign: TextAlign.center,
                          style: AppText.caption,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const GlassBottomNav(active: NavTab.attendance),
        ],
      ),
    );
  }

  Widget _statusLine(double? distance) {
    if (_locating) {
      return Row(
        children: [
          const SizedBox(width: 14, height: 14, child: AppSpinner(size: 14)),
          const SizedBox(width: 10),
          Text('Mengambil lokasi...', style: AppText.caption),
        ],
      );
    }
    if (_position == null) {
      return Row(
        children: [
          const Icon(Icons.location_off_rounded,
              size: 14, color: AppColors.plum),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _locationError ?? 'Tidak bisa mengambil lokasi',
              style: AppText.caption.copyWith(color: AppColors.plum),
            ),
          ),
          TextButton(
            onPressed: _locate,
            child: Text(
              'Coba Lagi',
              style: AppText.badge.copyWith(color: AppColors.plum),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Icon(
          _insideFence ? Icons.location_on_rounded : Icons.location_off_rounded,
          size: 14,
          color: AppColors.plum,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${Formatters.coordinates(_position!.latitude, _position!.longitude)}'
            ' • ${Formatters.distance(distance ?? 0)} dari kantor',
            style: AppText.caption.copyWith(color: AppColors.plum),
          ),
        ),
      ],
    );
  }
}
