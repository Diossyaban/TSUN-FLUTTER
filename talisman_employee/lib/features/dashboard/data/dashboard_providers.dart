import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dashboard_repository.dart';
import '../../auth/presentation/auth_controller.dart' show apiClientProvider;

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(apiClientProvider));
});

final menusProvider = FutureProvider<MenusResult>((ref) {
  return ref.watch(dashboardRepositoryProvider).fetchMenus();
});
