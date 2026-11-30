import 'package:geolocator/geolocator.dart';

class LocationFailure implements Exception {
  LocationFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract final class LocationService {
  /// High-accuracy fix with permission handling.
  ///
  /// Throws [LocationFailure] with the exact strings used by the legacy pages.
  static Future<Position> current() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw LocationFailure('Tidak bisa mengambil lokasi');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw LocationFailure('Tidak bisa mengambil lokasi');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 25),
      ),
    );
  }
}
