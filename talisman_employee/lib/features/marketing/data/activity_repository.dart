import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/activity.dart';
import '../../auth/presentation/auth_controller.dart' show apiClientProvider;

class ActivityRepository {
  ActivityRepository(this._api);

  final ApiClient _api;

  /// `GET /activities?mine=true` — G3: the legacy page listed every user's
  /// rows; the API filters by the token owner.
  Future<List<Activity>> list({bool mine = true}) async {
    final response = await _api.get(
      '/activities',
      query: {'mine': mine},
    );
    final raw = unwrap(response);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Activity.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<Activity> find(int id) async {
    final response = await _api.get('/activities/$id');
    return Activity.fromJson(unwrapMap(response));
  }

  /// G2: `add_activity.php` never inserted anything; this performs the real
  /// `POST /activities` against `m_activity`.
  Future<int> create(Activity activity) async {
    final response = await _api.post(
      '/activities',
      body: activity.toInputJson(),
    );
    return int.tryParse('${response['id'] ?? ''}') ?? 0;
  }

  Future<void> update(int id, Activity activity) async {
    await _api.put('/activities/$id', body: activity.toInputJson());
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(ref.watch(apiClientProvider));
});

final activitiesProvider = FutureProvider<List<Activity>>((ref) {
  return ref.watch(activityRepositoryProvider).list();
});

final activityDetailProvider =
    FutureProvider.family<Activity, int>((ref, id) {
  return ref.watch(activityRepositoryProvider).find(id);
});
