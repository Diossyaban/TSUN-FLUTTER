import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/device_label.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../core/utils/location_service.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/input_glass.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/attendance_repository.dart';
import '../data/selfie_camera.dart';
import 'widgets/selfie_preview.dart';

/// §4.5 — selfie + GPS + 100 m geofence, status "Masuk".
class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  final _keterangan = TextEditingController();
  final _camera = SelfieCameraController();
  Position? _position;
  String? _locationError;
  bool _locating = true;
  bool _busy = false;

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

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final position = _position;
    if (position == null) {
      await showAppDialog(
        context,
        title: 'Gagal',
        message: _locating ? 'Lokasi belum tersedia' : 'Lokasi belum tersedia',
        isError: true,
      );
      return;
    }
    final distance = _distanceMeters ?? 0;
    if (distance > AppConfig.geofenceMeters) {
      await showAppDialog(
        context,
        title: 'Gagal',
        message:
            'Jarak Anda ${distance.toStringAsFixed(0)} meter dari kantor (maks 100m)',
        isError: true,
      );
      return;
    }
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
    try {
      final device = await DeviceLabel.resolve();
      final message = await ref
          .read(attendanceRepositoryProvider)
          .submitAttendance(
            lat: position.latitude,
            lng: position.longitude,
            waktu: DateTime.now(),
            status: 'Masuk',
            device: device,
            keterangan: _keterangan.text.trim(),
            fotoDataUrl: foto,
          );
      if (!mounted) return;
      setState(() => _busy = false);
      await showAppDialog(
        context,
        title: 'Sukses',
        message: message,
      );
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
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            maxWidth: 620,
            child: GlassCard(
              radius: 28,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Absen Lokasi',
                    textAlign: TextAlign.center,
                    style:
                        AppText.pageTitle.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.x4l),
                  SelfiePreview(
                    controller: _camera,
                    onRetry: () => _camera.initialize(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _LocationLine(
                    locating: _locating,
                    position: _position,
                    distance: _distanceMeters,
                    error: _locationError,
                    onRetry: _locate,
                  ),
                  const SizedBox(height: AppSpacing.xl),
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
                    textStyle: AppText.button.copyWith(fontSize: 15),
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
          const GlassBottomNav(active: NavTab.attendance),
        ],
      ),
    );
  }
}

class _LocationLine extends StatelessWidget {
  const _LocationLine({
    required this.locating,
    required this.position,
    required this.distance,
    required this.error,
    required this.onRetry,
  });

  final bool locating;
  final Position? position;
  final double? distance;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (locating) {
      return Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: AppSpinner(size: 14),
          ),
          const SizedBox(width: 10),
          Text('Mengambil lokasi...', style: AppText.caption),
        ],
      );
    }
    if (position == null) {
      return Row(
        children: [
          const Icon(Icons.location_off_rounded,
              size: 14, color: AppColors.plum),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error ?? 'Tidak bisa mengambil lokasi',
              style: AppText.caption.copyWith(color: AppColors.plum),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Coba Lagi',
              style: AppText.badge.copyWith(color: AppColors.plum),
            ),
          ),
        ],
      );
    }
    final meters = distance ?? 0;
    final inside = meters <= AppConfig.geofenceMeters;
    return Row(
      children: [
        Icon(
          inside ? Icons.location_on_rounded : Icons.location_off_rounded,
          size: 14,
          color: AppColors.plum,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${Formatters.coordinates(position!.latitude, position!.longitude)}'
            ' • ${Formatters.distance(meters)} dari kantor'
            ' • akurasi ${position!.accuracy.toStringAsFixed(0)} m',
            style: AppText.caption.copyWith(color: AppColors.plum),
          ),
        ),
      ],
    );
  }
}
