import 'package:employee/core/utils/geo.dart';
import 'package:employee/core/utils/iso_week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IsoWeek', () {
    test('1 Jan 2026 (Thursday) belongs to week 1', () {
      expect(IsoWeek.weekOfYear(DateTime(2026, 1, 1)), 1);
    });

    test('31 Dec 2025 belongs to week 1 of 2026', () {
      expect(IsoWeek.weekOfYear(DateTime(2025, 12, 31)), 1);
    });

    test('30 Nov 2026 is week 49', () {
      expect(IsoWeek.weekOfYear(DateTime(2026, 11, 30)), 49);
    });

    test('weekStart always returns a Monday', () {
      final start = IsoWeek.weekStart(DateTime(2026, 11, 30));
      expect(start.weekday, DateTime.monday);
      expect(start, DateTime(2026, 11, 30));
    });

    test('weekStart of a Sunday points at the previous Monday', () {
      final start = IsoWeek.weekStart(DateTime(2026, 12, 6));
      expect(start, DateTime(2026, 11, 30));
    });
  });

  group('Geo', () {
    test('identical points are zero metres apart', () {
      expect(Geo.distanceBetween(-6.2, 106.8, -6.2, 106.8), 0);
    });

    test('office coordinate is inside its own 100 m fence', () {
      expect(
        Geo.insideGeofence(
          lat: -6.227920089300436,
          lng: 106.80623240543774,
          officeLat: -6.227920089300436,
          officeLng: 106.80623240543774,
          maxMeters: 100,
        ),
        isTrue,
      );
    });

    test('0.001 degree of latitude is ~111 m and rejected', () {
      final distance = Geo.distanceBetween(-6.2279, 106.8062, -6.2289, 106.8062);
      expect(distance, greaterThan(100));
      expect(distance, lessThan(115));
    });
  });
}
