import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/profile_data.dart';
import '../../auth/presentation/auth_controller.dart'
    show apiClientProvider, authControllerProvider;

class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  Future<ProfileData> fetch() async {
    final response = await _api.get('/profile');
    final map = response['data'] is Map
        ? (response['data'] as Map).cast<String, dynamic>()
        : response;
    return ProfileData.fromJson(map);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
});

final profileProvider = FutureProvider<ProfileData?>((ref) async {
  final auth = ref.watch(authControllerProvider);
  try {
    return await ref.watch(profileRepositoryProvider).fetch();
  } catch (_) {
    // §Lampiran C: fall back to the session data when the query returns
    // nothing.
    final user = auth.user;
    if (user == null) rethrow;
    return ProfileData(
      username: user.username,
      fullname: user.fullname,
      email: user.email,
      employeeId: user.employeeId,
      division: user.division,
    );
  }
});
