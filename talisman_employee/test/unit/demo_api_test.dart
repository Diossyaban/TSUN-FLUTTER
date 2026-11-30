import 'package:employee/core/network/api_exception.dart';
import 'package:employee/core/network/demo_api.dart';
import 'package:employee/core/utils/iso_week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DemoApi api;

  setUp(() => api = DemoApi());

  group('POST /auth/login', () {
    test('returns a token and the employee profile', () {
      final response = api.handle(
        'POST',
        '/auth/login',
        body: {'email': 'kresno@talisman.co.id', 'password': 'secret'},
      );
      expect(response['success'], isTrue);
      expect(response['token'], isNotEmpty);
      expect((response['user'] as Map)['fullname'], isNotEmpty);
    });

    test('rejects an invalid e-mail', () {
      expect(
        () => api.handle(
          'POST',
          '/auth/login',
          body: {'email': 'nope', 'password': 'secret'},
        ),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'AUTH_INVALID'),
        ),
      );
    });

    test('rejects an empty password', () {
      expect(
        () => api.handle(
          'POST',
          '/auth/login',
          body: {'email': 'kresno@talisman.co.id', 'password': ''},
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('per-account identity', () {
    test('the typed account decides the identity, not the seed', () {
      final response = api.handle('POST', '/auth/login', body: {
        'email': 'david.adrianus@talisman.co.id',
        'password': '2452355',
      });
      final user = (response['user'] as Map).cast<String, dynamic>();
      expect(user['email'], 'david.adrianus@talisman.co.id');
      expect(user['username'], 'david.adrianus');
      expect(user['fullname'], 'David Adrianus');
      expect(user['fullname'], isNot('Kresno Adi Nugroho'));
    });

    test('GET /me and GET /profile follow the signed-in account', () {
      api.handle('POST', '/auth/login', body: {
        'email': 'puji@talisman.co.id',
        'password': '12345',
      });

      final me = api.handle('GET', '/me');
      expect((me['data'] as Map)['email'], 'puji@talisman.co.id');

      final profile = api.handle('GET', '/profile');
      final data = (profile['data'] as Map).cast<String, dynamic>();
      final user = (data['user'] as Map).cast<String, dynamic>();
      expect(user['email'], 'puji@talisman.co.id');
      expect(user['fullname'], 'Puji');
      // no invented reporting line for derived accounts
      expect(data['managers'], isEmpty);
    });

    test('e-mail is matched case-insensitively', () {
      final response = api.handle('POST', '/auth/login', body: {
        'email': 'David.Adrianus@Talisman.co.id',
        'password': '2452355',
      });
      final user = (response['user'] as Map).cast<String, dynamic>();
      expect(user['email'], 'david.adrianus@talisman.co.id');
      expect(user['fullname'], 'David Adrianus');
    });

    test('activities and attendance are isolated between accounts', () {
      api.handle('POST', '/auth/login', body: {
        'email': 'david.adrianus@talisman.co.id',
        'password': '2452355',
      });
      final created = api.handle('POST', '/activities', body: {
        'producer': 'David Adrianus',
        'business_development': 'Dewi Anggraini',
        'client_prospect_name': 'PT Rahasia David',
        'type_of_business': 'Direct',
      });
      final davidActivityId = created['id'] as int;
      final davidList = api.handle('GET', '/activities');
      expect(
        (davidList['data'] as List)
            .any((row) => (row as Map)['client_prospect_name'] ==
                'PT Rahasia David'),
        isTrue,
      );

      api.handle('POST', '/auth/login', body: {
        'email': 'puji@talisman.co.id',
        'password': '12345',
      });
      final pujiList = api.handle('GET', '/activities');
      expect(
        (pujiList['data'] as List)
            .any((row) => (row as Map)['client_prospect_name'] ==
                'PT Rahasia David'),
        isFalse,
      );
      expect(
        () => api.handle('GET', '/activities/$davidActivityId'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NOT_FOUND')),
      );
    });

    test('login resets the previous account', () {
      api.handle('POST', '/auth/login', body: {
        'email': 'kresno@talisman.co.id',
        'password': 'secret',
      });
      api.handle('POST', '/auth/login', body: {
        'email': 'david.adrianus@talisman.co.id',
        'password': '2452355',
      });
      final me = api.handle('GET', '/me');
      expect((me['data'] as Map)['email'], 'david.adrianus@talisman.co.id');
    });
  });

  group('POST /attendance', () {
    test('stores a row when inside the geofence', () {
      final response = api.handle('POST', '/attendance', body: {
        'lat': -6.227920089300436,
        'lng': 106.80623240543774,
        'waktu': DateTime.now().toIso8601String(),
        'status': 'Masuk',
        'device': 'test',
        'keterangan': 'unit test',
        'foto': 'data:image/jpeg;base64,AAAA',
      });
      expect(response['success'], isTrue);
      final list = api.handle('GET', '/attendance', query: {
        'month': DateTime.now().month,
        'year': DateTime.now().year,
      });
      expect((list['data'] as List), isNotEmpty);
    });

    test('rejects a position more than 100 m away with the distance', () {
      expect(
        () => api.handle('POST', '/attendance', body: {
          'lat': -6.23,
          'lng': 106.81,
          'waktu': DateTime.now().toIso8601String(),
          'status': 'Masuk',
          'device': 'test',
        }),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'GEO_OUT_OF_RANGE')
              .having((e) => e.distance, 'distance', greaterThan(100)),
        ),
      );
    });

    test('history rows carry the ISO week', () {
      final list = api.handle('GET', '/attendance', query: {
        'month': DateTime.now().month,
        'year': DateTime.now().year,
      });
      for (final row in (list['data'] as List).cast<Map>()) {
        final waktu = DateTime.parse(row['waktu'] as String);
        expect(row['week'], IsoWeek.weekOfYear(waktu));
      }
    });
  });

  group('activities', () {
    test('list, create, read and update', () {
      final initial = api.handle('GET', '/activities');
      final before = (initial['data'] as List).length;
      final created = api.handle('POST', '/activities', body: {
        'producer': 'Test Producer',
        'business_development': 'Test BD',
        'client_prospect_name': 'PT Unit Test',
        'type_of_business': 'Direct',
      });
      final id = created['id'] as int;
      expect(id, greaterThan(0));

      final after = api.handle('GET', '/activities');
      expect((after['data'] as List).length, before + 1);

      final single = api.handle('GET', '/activities/$id');
      expect((single['data'] as Map)['client_prospect_name'], 'PT Unit Test');

      api.handle('PUT', '/activities/$id', body: {
        'client_prospect_name': 'PT Unit Test Updated',
      });
      final updated = api.handle('GET', '/activities/$id');
      expect(
        (updated['data'] as Map)['client_prospect_name'],
        'PT Unit Test Updated',
      );
    });

    test('create requires business development and client name', () {
      expect(
        () => api.handle('POST', '/activities', body: {'producer': 'x'}),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'VALIDATION'),
        ),
      );
    });

    test('blank producer falls back to the signed-in full name', () {
      final created = api.handle('POST', '/activities', body: {
        'business_development': 'Dewi Anggraini',
        'client_prospect_name': 'PT Tanpa Producer',
      });
      final id = created['id'] as int;
      final row = api.handle('GET', '/activities/$id');
      expect((row['data'] as Map)['producer'], 'Kresno Adi Nugroho');
    });
  });

  group('office', () {
    test('summary keeps the legacy counts', () {
      final response = api.handle('GET', '/office/summary');
      final modules = (response['data'] as List).cast<Map>();
      final letter = modules.firstWhere((m) => m['key'] == 'letter');
      expect(letter['count'], 41);
      final form = modules.firstWhere((m) => m['key'] == 'form');
      expect(form['count'], 8);
      expect(modules.length, 5);
    });
  });

  test('qr verification is intentionally not implemented (G1)', () {
    expect(
      () => api.handle('POST', '/qr/verify', body: {'code': 'X'}),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NOT_FOUND')),
    );
  });
}
