import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/attendance_record.dart';
import '../../auth/presentation/auth_controller.dart' show apiClientProvider;

class AttendanceRepository {
  AttendanceRepository(this._api);

  final ApiClient _api;

  /// `POST /attendance` — selfie + GPS + geofence (100 m enforced server side
  /// too, so a spoofed client cannot bypass it).
  Future<String> submitAttendance({
    required double lat,
    required double lng,
    required DateTime waktu,
    required String status,
    required String device,
    String keterangan = '',
    String? fotoDataUrl,
  }) async {
    final response = await _api.post('/attendance', body: {
      'lat': lat,
      'lng': lng,
      'waktu': waktu.toIso8601String(),
      'status': status,
      'device': device,
      'keterangan': keterangan,
      'foto': fotoDataUrl,
    });
    return (response['message'] ?? 'Absen berhasil disimpan.').toString();
  }

  /// `POST /attendance/marketing` — the server merges today's date with
  /// `waktu` (HH:MM) and stores `Masuk`.
  Future<String> submitMarketingAttendance({
    required double lat,
    required double lng,
    required String waktuHm,
    String keterangan = '',
    String? fotoDataUrl,
  }) async {
    final response = await _api.post('/attendance/marketing', body: {
      'lat': lat,
      'lng': lng,
      'waktu': waktuHm,
      'keterangan': keterangan,
      'foto': fotoDataUrl,
    });
    return (response['message'] ?? 'Absen berhasil disimpan.').toString();
  }

  Future<List<AttendanceRecord>> history({
    required int month,
    required int year,
  }) async {
    final response = await _api.get(
      '/attendance',
      query: {'month': month, 'year': year},
    );
    final raw = unwrap(response);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => AttendanceRecord.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<String> exportCsv({required int month, required int year}) {
    return _api.getText(
      '/attendance/export',
      query: {'month': month, 'year': year},
    );
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(apiClientProvider));
});

typedef AttendanceQuery = ({int month, int year});

final attendanceHistoryProvider =
    FutureProvider.family<List<AttendanceRecord>, AttendanceQuery>(
  (ref, query) => ref
      .watch(attendanceRepositoryProvider)
      .history(month: query.month, year: query.year),
);
