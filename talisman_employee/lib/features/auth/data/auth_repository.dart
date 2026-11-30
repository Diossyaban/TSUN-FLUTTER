import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/app_user.dart';

class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final AppUser user;
}

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  /// `POST /auth/login` — mirrors the comparison done by `login.php` but
  /// returns JSON instead of an HTML redirect.
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    final token = (response['token'] ?? '').toString();
    final userJson = response['user'];
    if (token.isEmpty || userJson is! Map) {
      throw ApiException('AUTH_INVALID', 'Invalid email or password.');
    }
    return LoginResult(
      token: token,
      user: AppUser.fromJson(userJson.cast<String, dynamic>()),
    );
  }

  Future<void> logout() async {
    await _api.post('/auth/logout');
  }
}
