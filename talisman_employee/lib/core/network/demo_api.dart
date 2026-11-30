import 'dart:convert';

import '../../features/auth/domain/app_user.dart';
import '../config/app_config.dart';
import '../utils/geo.dart';
import '../utils/iso_week.dart';
import 'api_exception.dart';

/// In-memory stand-in for the Phase-8 JSON API.
///
/// It mirrors the tables inventoried in §7.1 (`m_login`, `m_activity`,
/// `absen_log`, menus, `m_mapping_disposition`) so the UI can be exercised
/// before the PHP endpoints exist. Nothing is persisted to disk.
///
/// Accounts are resolved from the e-mail that logs in, so signing in as
/// `david.adrianus@…` never returns Kresno's identity or rows. When no token is
/// bound (unit tests, first exploration) the default demo account is used.
class DemoApi {
  DemoApi();

  static const AppUser _demoDefault = AppUser(
    username: 'kresno',
    fullname: 'Kresno Adi Nugroho',
    email: 'kresno@talisman.co.id',
    employeeId: 'TSN-0192',
    division: 'Marketing & Business Development',
  );

  final Map<String, AppUser> _accounts = {};
  final Map<String, List<Map<String, dynamic>>> _activities = {};
  final Map<String, List<Map<String, dynamic>>> _attendance = {};
  int _activitySeq = 0;
  int _attendanceSeq = 0;

  AppUser? _currentUser;

  /// `ApiClient` forwards the bearer token here. In demo mode the token carries
  /// the e-mail, which is what keeps the session on the right account after a
  /// restart (the persisted token is replayed before any screen loads).
  set token(String? value) {
    final email = _emailFromToken(value);
    if (email == null) {
      if (value == null || value.isEmpty) _currentUser = null;
      return;
    }
    _currentUser = _accountFor(email);
    _ensureSeeded(_currentUser!);
  }

  AppUser get _active {
    final user = _currentUser ?? _demoDefault;
    _ensureSeeded(user);
    return user;
  }

  static const List<Map<String, dynamic>> _managers = [
    {
      'fullname': 'Dewi Anggraini',
      'level': 'Level 1',
      'email': 'dewi.anggraini@talisman.co.id',
    },
    {
      'fullname': 'Budi Santoso',
      'level': 'Level 2',
      'email': 'budi.santoso@talisman.co.id',
    },
    {
      'fullname': 'Rina Kusuma',
      'level': 'Level 3',
      'email': 'rina.kusuma@talisman.co.id',
    },
  ];

  static const List<Map<String, dynamic>> _menus = [
    {
      'menu_name': 'e-Marketing',
      'icon': '',
      'link': 'menu_marketing.php',
    },
    {
      'menu_name': 'e-Human Capital',
      'icon': '',
      'link': 'absen_history.php',
    },
    {
      'menu_name': 'e-Placement & Servicing',
      'icon': '',
      'link': 'reimbursement.php',
    },
    {
      'menu_name': 'e-General Affairs',
      'icon': '',
      'link': 'absen_history.php',
    },
    {
      'menu_name': 'e-Risk Management',
      'icon': '',
      'link': 'profile.php',
    },
    {
      'menu_name': 'e-Internal Audit',
      'icon': '',
      'link': 'camera_qr.php',
    },
  ];

  /* ---------------------------------------------------------------------
   * Accounts
   * ------------------------------------------------------------------ */

  String _issueToken(String email) {
    final encoded = base64Url.encode(utf8.encode(email)).replaceAll('=', '');
    return 'demo.$encoded.${DateTime.now().millisecondsSinceEpoch}';
  }

  String? _emailFromToken(String? token) {
    if (token == null || !token.startsWith('demo.')) return null;
    final parts = token.split('.');
    if (parts.length < 3) return null;
    try {
      var payload = parts[1];
      while (payload.length % 4 != 0) {
        payload = '$payload=';
      }
      final decoded = utf8.decode(base64Url.decode(payload));
      return decoded.contains('@') ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  AppUser _accountFor(String rawEmail) {
    final email = rawEmail.trim().toLowerCase();
    if (email == _demoDefault.email) {
      _accounts[email] = _demoDefault;
      return _demoDefault;
    }
    final cached = _accounts[email];
    if (cached != null) return cached;

    final local = email.split('@').first;
    final user = AppUser(
      username: local,
      fullname: _prettifyName(local),
      email: email,
      // Master data (employee id, division, hierarchy) only exists in the real
      // tables — the demo leaves it empty instead of inventing values.
      employeeId: null,
      division: null,
    );
    _accounts[email] = user;
    return user;
  }

  static String _prettifyName(String local) {
    final parts = local
        .split(RegExp(r'[._\-+]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part.length == 1
            ? part.toUpperCase()
            : part[0].toUpperCase() + part.substring(1))
        .toList();
    return parts.isEmpty ? local : parts.join(' ');
  }

  /* ---------------------------------------------------------------------
   * Seed data (per account)
   * ------------------------------------------------------------------ */

  void _ensureSeeded(AppUser user) {
    _activities.putIfAbsent(user.email, () => _seedActivities(user));
    _attendance.putIfAbsent(user.email, () => _seedAttendance(user));
  }

  List<Map<String, dynamic>> _seedActivities(AppUser user) {
    final rows = <Map<String, dynamic>>[];

    void add({
      required String client,
      required String bd,
      required String type,
      required String cob,
      required double premium,
      required double brokerage,
      required double closing,
      required String status,
      required String proposal,
      required String remark,
      required String effectiveDate,
      required String submitTsun,
    }) {
      _activitySeq += 1;
      rows.add({
        'id': _activitySeq,
        'producer': user.fullname,
        'business_development': bd,
        'type_of_business': type,
        'client_prospect_name': client,
        'class_of_business': cob,
        'placement_handler': 'Placement Team',
        'effective_date': effectiveDate,
        'curr': 'IDR',
        'estimated_premium': premium,
        'percent_brokerage': brokerage,
        'estimated_brokerage': premium * brokerage / 100,
        'existing_insurer': 'PT Asuransi Umum',
        'existing_broker': '-',
        'closing_possibility': closing,
        'submit_tsun': submitTsun,
        'proposal_status': proposal,
        'status': status,
        'remark': remark,
        'email': user.email,
        'created_at': submitTsun,
      });
    }

    add(
      client: 'PT Sinar Mas Agro Resources',
      bd: 'Dewi Anggraini',
      type: 'Direct',
      cob: 'Property All Risks',
      premium: 1250000000,
      brokerage: 12.5,
      closing: 75,
      status: 'Open',
      proposal: 'Submitted',
      remark: 'Menunggu konfirmasi underwriting dari insurer utama.',
      effectiveDate: '2026-12-15',
      submitTsun: '2026-11-10',
    );
    add(
      client: 'Bank Syariah Indonesia',
      bd: 'Budi Santoso',
      type: 'Bank',
      cob: 'Fire Insurance',
      premium: 480000000,
      brokerage: 10,
      closing: 60,
      status: 'Bind',
      proposal: 'Approved',
      remark: 'Bind cover efektif awal bulan depan.',
      effectiveDate: '2026-12-01',
      submitTsun: '2026-11-02',
    );
    add(
      client: 'PT Wings Surya',
      bd: 'Dewi Anggraini',
      type: 'Cross Selling',
      cob: 'Marine Cargo',
      premium: 275000000,
      brokerage: 8.5,
      closing: 35,
      status: 'Loss',
      proposal: 'Rejected',
      remark: 'Kalah harga dari broker kompetitor.',
      effectiveDate: '2026-10-20',
      submitTsun: '2026-10-01',
    );
    return rows;
  }

  List<Map<String, dynamic>> _seedAttendance(AppUser user) {
    final now = DateTime.now();
    final rows = <Map<String, dynamic>>[];
    for (var i = 0; i < 9; i++) {
      final day = now.subtract(Duration(days: i * 3));
      _attendanceSeq += 1;
      rows.add({
        'id': _attendanceSeq,
        'email': user.email,
        'waktu': DateTime(day.year, day.month, day.day, 8, 5 + i)
            .toIso8601String(),
        'lat': AppConfig.officeLat + 0.00002 * i,
        'lng': AppConfig.officeLng - 0.00001 * i,
        'status': i == 4 ? 'Izin' : 'Masuk',
        'device': 'Android • Flutter',
        'keterangan': i == 4 ? 'Keperluan keluarga' : 'Absen kantor',
        'foto_path': null,
        'created_at': DateTime(day.year, day.month, day.day, 8, 5 + i)
            .toIso8601String(),
      });
    }
    return rows;
  }

  /* ---------------------------------------------------------------------
   * Routing
   * ------------------------------------------------------------------ */

  Map<String, dynamic> _ok(Object? data) => {'success': true, 'data': data};

  Map<String, dynamic> handle(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) {
    final payload =
        body is Map ? body.cast<String, dynamic>() : <String, dynamic>{};
    switch (method) {
      case 'POST':
        if (path == '/auth/login') {
          final email =
              (payload['email'] ?? '').toString().trim().toLowerCase();
          final password = (payload['password'] ?? '').toString();
          if (email.isEmpty || password.isEmpty) {
            throw ApiException('VALIDATION', 'Email dan password wajib diisi.');
          }
          if (!email.contains('@') || password.length < 4) {
            throw ApiException('AUTH_INVALID', 'Invalid email or password.');
          }
          final user = _accountFor(email);
          _currentUser = user;
          _ensureSeeded(user);
          return {
            'success': true,
            'token': _issueToken(email),
            'user': user.toJson(),
          };
        }
        if (path == '/auth/logout') {
          _currentUser = null;
          return {'success': true};
        }
        if (path == '/attendance' || path == '/attendance/marketing') {
          return _createAttendance(path, payload);
        }
        if (path == '/activities') {
          return _createActivity(payload);
        }
        if (path == '/qr/verify') {
          // G1 — the verification endpoint does not exist yet.
          throw ApiException('NOT_FOUND', 'Verifikasi QR belum tersedia.');
        }
      case 'GET':
        if (path == '/me') return _ok(_active.toJson());
        if (path == '/menus') return _ok(_menus);
        if (path == '/profile') {
          final user = _active;
          return _ok({
            'user': user.toJson(),
            // Only the seeded account has a demo reporting line; everyone else
            // gets an empty list and the section is hidden (§4.11).
            'managers': user.email == _demoDefault.email ? _managers : const [],
          });
        }
        if (path == '/attendance') {
          return _ok(
            _attendanceFor(
              email: _active.email,
              month: query?['month'],
              year: query?['year'],
            ),
          );
        }
        if (path == '/activities') {
          final rows = _activities[_active.email] ?? const [];
          return _ok(rows.reversed.toList());
        }
        if (path.startsWith('/activities/')) {
          final id = int.tryParse(path.split('/').last);
          final rows = _activities[_active.email] ?? const [];
          final found = rows.where((a) => a['id'] == id).toList();
          if (found.isEmpty) {
            throw ApiException('NOT_FOUND', 'Activity tidak ditemukan.');
          }
          return _ok(found.first);
        }
        if (path == '/office/summary') return _ok(_officeSummary);
        if (path.startsWith('/office/')) {
          final key = path.split('/').last;
          final module = _officeSummary.firstWhere(
            (m) => m['key'] == key,
            orElse: () =>
                throw ApiException('NOT_FOUND', 'Modul tidak ditemukan.'),
          );
          return _ok(module);
        }
      case 'PUT':
        if (path.startsWith('/activities/')) {
          final id = int.tryParse(path.split('/').last);
          final rows = _activities[_active.email] ?? const [];
          final index = rows.indexWhere((a) => a['id'] == id);
          if (index == -1) {
            throw ApiException('NOT_FOUND', 'Activity tidak ditemukan.');
          }
          rows[index] = {
            ...rows[index],
            ...payload,
            'id': id,
            'producer': (payload['producer'] ?? '').toString().trim().isEmpty
                ? _active.fullname
                : payload['producer'],
            'email': _active.email,
          };
          return _ok(rows[index]);
        }
    }
    throw ApiException('NOT_FOUND', 'Endpoint tidak ditemukan: $method $path');
  }

  Map<String, dynamic> _createAttendance(
    String path,
    Map<String, dynamic> payload,
  ) {
    final user = _active;
    final lat = double.tryParse('${payload['lat'] ?? ''}');
    final lng = double.tryParse('${payload['lng'] ?? ''}');
    if (lat == null || lng == null) {
      throw ApiException('VALIDATION', 'Koordinat tidak valid.');
    }
    final distance = Geo.distanceBetween(
      lat,
      lng,
      AppConfig.officeLat,
      AppConfig.officeLng,
    );
    if (distance > AppConfig.geofenceMeters) {
      throw ApiException(
        'GEO_OUT_OF_RANGE',
        'Jarak Anda ${distance.toStringAsFixed(0)} meter dari kantor (maks 100m)',
        distance: distance,
      );
    }
    final foto = (payload['foto'] ?? '').toString();
    if (foto.isNotEmpty && !foto.startsWith('data:image/')) {
      throw ApiException('PHOTO_INVALID', 'Format foto tidak valid.');
    }
    final now = DateTime.now();
    final isMarketing = path.endsWith('/marketing');
    DateTime waktu;
    if (isMarketing) {
      final hm = (payload['waktu'] ?? '').toString();
      final parts = hm.split(':');
      final hour =
          parts.length > 1 ? int.tryParse(parts[0]) ?? now.hour : now.hour;
      final minute =
          parts.length > 1 ? int.tryParse(parts[1]) ?? now.minute : now.minute;
      waktu = DateTime(now.year, now.month, now.day, hour, minute);
    } else {
      waktu = DateTime.tryParse('${payload['waktu'] ?? ''}') ?? now;
    }
    _attendanceSeq += 1;
    final row = {
      'id': _attendanceSeq,
      'email': user.email,
      'waktu': waktu.toIso8601String(),
      'lat': lat,
      'lng': lng,
      'status': isMarketing ? 'Masuk' : (payload['status'] ?? 'Masuk'),
      'device': isMarketing ? 'Flutter Marketing' : payload['device'],
      'keterangan': payload['keterangan'] ?? '',
      'foto_path': foto.isEmpty ? null : foto,
      'created_at': now.toIso8601String(),
    };
    _attendance.putIfAbsent(user.email, () => []).add(row);
    return {
      'success': true,
      'id': _attendanceSeq,
      'message': 'Absen berhasil disimpan.',
    };
  }

  Map<String, dynamic> _createActivity(Map<String, dynamic> payload) {
    for (final field in const [
      'business_development',
      'client_prospect_name',
    ]) {
      if ((payload[field] ?? '').toString().trim().isEmpty) {
        throw ApiException('VALIDATION', '$field is required.');
      }
    }
    final user = _active;
    _activitySeq += 1;
    final producer = (payload['producer'] ?? '').toString().trim();
    final row = {
      ...payload,
      'producer': producer.isEmpty ? user.fullname : producer,
      'id': _activitySeq,
      'email': user.email,
      'created_at': DateTime.now().toIso8601String(),
    };
    _activities.putIfAbsent(user.email, () => []).add(row);
    return {'success': true, 'id': _activitySeq, 'data': row};
  }

  List<Map<String, dynamic>> _attendanceFor({
    required String email,
    Object? month,
    Object? year,
  }) {
    final now = DateTime.now();
    final m = int.tryParse('${month ?? ''}') ?? now.month;
    final y = int.tryParse('${year ?? ''}') ?? now.year;
    final rows = _attendance[email] ?? const <Map<String, dynamic>>[];
    return rows
        .where((row) {
          final waktu = DateTime.parse(row['waktu'] as String);
          return waktu.month == m && waktu.year == y;
        })
        .map((row) {
          final waktu = DateTime.parse(row['waktu'] as String);
          return {...row, 'week': IsoWeek.weekOfYear(waktu)};
        })
        .toList()
      ..sort((a, b) => (b['waktu'] as String).compareTo(a['waktu'] as String));
  }

  String attendanceCsv({required int month, required int year}) {
    final rows = _attendanceFor(
      email: _active.email,
      month: month,
      year: year,
    );
    final buffer = StringBuffer(
      'Tanggal & Waktu,Status,Keterangan,Latitude,Longitude,Device,Foto\r\n',
    );
    for (final row in rows) {
      final waktu = DateTime.parse(row['waktu'] as String);
      buffer.writeln([
        waktu.toIso8601String(),
        row['status'],
        '"${(row['keterangan'] ?? '').toString().replaceAll('"', '""')}"',
        row['lat'],
        row['lng'],
        row['device'],
        row['foto_path'] ?? '',
      ].join(','));
    }
    return buffer.toString();
  }

  static const List<Map<String, dynamic>> _officeSummary = [
    {
      'key': 'letter',
      'title': 'e-Letter',
      'icon': 'document',
      'count': 41,
      'items': [
        {'label': 'Agreement', 'count': 15},
        {'label': 'Internal Memo', 'count': 2},
        {'label': 'Letterhead', 'count': 12},
        {'label': 'Minute of Meeting', 'count': 7},
        {'label': 'Power of Attorney', 'count': 2},
        {'label': 'Proposal', 'count': 1},
        {'label': 'Statement Letter', 'count': 1},
      ],
    },
    {
      'key': 'form',
      'title': 'e-Form',
      'icon': 'layers',
      'count': 8,
      'items': [
        {'label': 'Operational', 'count': 2},
        {'label': 'Cash Receipt', 'count': 2},
        {'label': 'Settlement', 'count': 2},
        {'label': 'Attendance Approval', 'count': 2},
      ],
    },
    {
      'key': 'booking',
      'title': 'e-Booking',
      'icon': 'calendar',
      'count': 0,
      'items': <Map<String, dynamic>>[],
    },
    {
      'key': 'delivery',
      'title': 'e-Delivery',
      'icon': 'office',
      'count': 0,
      'items': <Map<String, dynamic>>[],
    },
    {
      'key': 'library',
      'title': 'e-Library',
      'icon': 'laptop',
      'count': 0,
      'items': <Map<String, dynamic>>[],
    },
  ];
}
