/// Error contract from §6.2. Every failure surfaced to the UI goes through
/// this type so dialogs can render one consistent shape.
class ApiException implements Exception {
  ApiException(
    this.code,
    this.message, {
    this.statusCode,
    this.distance,
  });

  final String code;
  final String message;
  final int? statusCode;
  final double? distance;

  static ApiException fromResponse(int status, dynamic body) {
    if (body is Map) {
      return ApiException(
        (body['code'] ?? 'SERVER').toString(),
        (body['message'] ?? 'Terjadi kesalahan pada server.').toString(),
        statusCode: status,
        distance: body['distance'] is num
            ? (body['distance'] as num).toDouble()
            : null,
      );
    }
    return ApiException('SERVER', 'Terjadi kesalahan pada server.',
        statusCode: status);
  }

  static ApiException network([Object? cause]) => ApiException(
        'NETWORK',
        'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
        statusCode: null,
      )..cause = cause;

  Object? cause;

  @override
  String toString() => 'ApiException($code): $message';
}
