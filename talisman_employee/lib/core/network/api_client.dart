import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'demo_api.dart';

/// Single HTTP entry point. Every repository talks to the thin JSON API of
/// §6.2 through this class; when [AppConfig.demoMode] is on, the same contract
/// is served by [DemoApi] without touching the network.
class ApiClient {
  ApiClient({
    String? baseUrl,
    bool? demo,
    Dio? dio,
  })  : baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        demo = demo ?? AppConfig.demoMode,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 60),
                headers: {'Accept': 'application/json'},
              ),
            );

  final String baseUrl;
  final bool demo;
  final Dio _dio;
  final DemoApi _demoApi = DemoApi();

  void setToken(String? token) {
    _demoApi.token = token;
    if (token == null || token.isEmpty) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _request('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _request('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _request('PUT', path, body: body);

  Future<String> getText(String path, {Map<String, dynamic>? query}) async {
    if (demo) {
      final month = int.tryParse('${query?['month'] ?? ''}') ??
          DateTime.now().month;
      final year =
          int.tryParse('${query?['year'] ?? ''}') ?? DateTime.now().year;
      return _demoApi.attendanceCsv(month: month, year: year);
    }
    try {
      final response = await _dio.get<String>(
        path,
        queryParameters: query,
        options: Options(responseType: ResponseType.plain),
      );
      return response.data ?? '';
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    if (demo) {
      return _demoApi.handle(method, path, query: query, body: body);
    }
    try {
      final Response<dynamic> response;
      switch (method) {
        case 'POST':
          response = await _dio.post(path, data: body, queryParameters: query);
        case 'PUT':
          response = await _dio.put(path, data: body, queryParameters: query);
        default:
          response = await _dio.get(path, queryParameters: query);
      }
      final data = response.data;
      if (data is Map<String, dynamic>) {
        if (data['success'] == false) {
          throw ApiException.fromResponse(response.statusCode ?? 500, data);
        }
        return data;
      }
      return {'success': true, 'data': data};
    } on ApiException {
      rethrow;
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
    final response = error.response;
    if (response != null && response.data != null) {
      final data = response.data;
      if (data is Map) {
        return ApiException.fromResponse(
          response.statusCode ?? 500,
          data.cast<String, dynamic>(),
        );
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ApiException('NETWORK', 'Koneksi ke server timeout.');
    }
    return ApiException.network(error);
  }
}

/// Extracts the `data` member of a successful envelope.
dynamic unwrap(Map<String, dynamic> body) => body['data'] ?? body;

List<Map<String, dynamic>> unwrapList(Map<String, dynamic> body) {
  final data = body['data'];
  if (data is List) {
    return data
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);
  }
  return const [];
}

Map<String, dynamic> unwrapMap(Map<String, dynamic> body) {
  final data = body['data'];
  if (data is Map) return data.cast<String, dynamic>();
  return body;
}
