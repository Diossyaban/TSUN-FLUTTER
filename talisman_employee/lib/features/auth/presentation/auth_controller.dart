import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/session_store.dart';
import '../data/auth_repository.dart';
import '../domain/app_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.token,
    this.user,
    this.error,
  });

  final AuthStatus status;
  final String? token;
  final AppUser? user;
  final String? error;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    AppUser? user,
    String? error,
  }) =>
      AuthState(
        status: status ?? this.status,
        token: token ?? this.token,
        user: user ?? this.user,
        error: error,
      );
}

final sessionStoreProvider =
    Provider<SessionStore>((ref) => SessionStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(() => client.setToken(null));
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    api: ref.watch(apiClientProvider),
    repository: ref.watch(authRepositoryProvider),
    store: ref.watch(sessionStoreProvider),
  );
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authControllerProvider).user;
});

class AuthController extends StateNotifier<AuthState> {
  AuthController({
    required ApiClient api,
    required AuthRepository repository,
    required SessionStore store,
  })  : _api = api,
        _repository = repository,
        _store = store,
        super(const AuthState()) {
    _restore();
  }

  final ApiClient _api;
  final AuthRepository _repository;
  final SessionStore _store;
  bool _restored = false;

  Future<void> _restore() async {
    final snapshot = await _store.read().timeout(
          const Duration(seconds: 5),
          onTimeout: () => const SessionSnapshot(),
        );
    _restored = true;
    if (!mounted) return;
    if (snapshot.isValid) {
      _api.setToken(snapshot.token);
      state = AuthState(
        status: AuthStatus.authenticated,
        token: snapshot.token,
        user: snapshot.user,
      );
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(error: null);
    try {
      final result = await _repository.login(email: email, password: password);
      _api.setToken(result.token);
      await _store.write(token: result.token, user: result.user);
      state = AuthState(
        status: AuthStatus.authenticated,
        token: result.token,
        user: result.user,
      );
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: error.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'Invalid email or password.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {
      // a local logout must still succeed if the network fails
    }
    _api.setToken(null);
    await _store.clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Used by splash: wait until the persisted session has been resolved.
  Future<void> awaitRestored() async {
    var guard = 0;
    while (!_restored && guard < 50) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      guard++;
    }
  }
}
