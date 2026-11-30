import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/office_module.dart';
import '../../auth/presentation/auth_controller.dart' show apiClientProvider;

class OfficeRepository {
  OfficeRepository(this._api);

  final ApiClient _api;

  Future<List<OfficeModule>> summary() async {
    final response = await _api.get('/office/summary');
    final raw = unwrap(response);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => OfficeModule.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<OfficeModule> detail(String module) async {
    final response = await _api.get('/office/$module');
    return OfficeModule.fromJson(unwrapMap(response));
  }
}

final officeRepositoryProvider = Provider<OfficeRepository>((ref) {
  return OfficeRepository(ref.watch(apiClientProvider));
});

final officeSummaryProvider = FutureProvider<List<OfficeModule>>((ref) {
  return ref.watch(officeRepositoryProvider).summary();
});

final officeDetailProvider =
    FutureProvider.family<OfficeModule, String>((ref, module) {
  return ref.watch(officeRepositoryProvider).detail(module);
});
