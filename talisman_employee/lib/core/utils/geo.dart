import 'dart:math' as math;

abstract final class Geo {
  static const double earthRadiusMeters = 6371000;

  /// Great-circle distance in metres (same result as the PHP haversine).
  static double distanceBetween(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static double _rad(double deg) => deg * math.pi / 180;

  /// Distances below this are effectively "at the office".
  static bool insideGeofence({
    required double lat,
    required double lng,
    required double officeLat,
    required double officeLng,
    required double maxMeters,
  }) =>
      distanceBetween(lat, lng, officeLat, officeLng) <= maxMeters;
}
