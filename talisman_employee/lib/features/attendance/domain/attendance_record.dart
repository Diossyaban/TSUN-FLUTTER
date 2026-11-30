import '../../../core/utils/iso_week.dart';

/// One row of the existing `absen_log` table (§7.1).
class AttendanceRecord {
  const AttendanceRecord({
    this.id,
    required this.waktu,
    required this.status,
    this.keterangan = '',
    this.lat,
    this.lng,
    this.fotoPath,
    this.device,
    this.week,
  });

  final int? id;
  final DateTime waktu;
  final String status;
  final String keterangan;
  final double? lat;
  final double? lng;
  final String? fotoPath;
  final String? device;

  /// ISO week number; computed locally when the server omits it.
  final int? week;

  int get isoWeek => week ?? IsoWeek.weekOfYear(waktu);

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final rawWaktu = (json['waktu'] ?? '').toString();
    final parsed = DateTime.tryParse(rawWaktu.replaceFirst(' ', 'T'));
    return AttendanceRecord(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse('${json['id'] ?? ''}'),
      waktu: parsed ?? DateTime.now(),
      status: (json['status'] ?? '').toString(),
      keterangan: (json['keterangan'] ?? '').toString(),
      lat: json['lat'] == null ? null : double.tryParse('${json['lat']}'),
      lng: json['lng'] == null ? null : double.tryParse('${json['lng']}'),
      fotoPath: json['fotoUrl']?.toString() ?? json['foto_path']?.toString(),
      device: json['device']?.toString(),
      week: json['week'] is num
          ? (json['week'] as num).toInt()
          : int.tryParse('${json['week'] ?? ''}'),
    );
  }
}
