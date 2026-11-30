import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/attendance/presentation/attendance_history_page.dart';
import '../features/attendance/presentation/attendance_page.dart';
import '../features/attendance/presentation/marketing_attendance_page.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/kitchen_sink/presentation/kitchen_sink_page.dart';
import '../features/location/presentation/location_page.dart';
import '../features/marketing/presentation/activity_form_page.dart';
import '../features/marketing/presentation/activity_list_page.dart';
import '../features/marketing/presentation/marketing_page.dart';
import '../features/office/presentation/office_detail_page.dart';
import '../features/office/presentation/office_page.dart';
import '../features/placeholder/menu_unavailable_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/scan/presentation/scan_page.dart';
import '../features/splash/presentation/splash_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    if (previous?.status != next.status) refresh.value++;
  });

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final onAuthScreen = location == '/login' || location == '/splash';

      if (auth.status == AuthStatus.unknown) {
        return location == '/splash' ? null : '/splash';
      }
      if (!auth.isAuthenticated && !onAuthScreen) return '/login';
      if (auth.isAuthenticated && location == '/login') return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
      GoRoute(path: '/scan', builder: (_, __) => const ScanPage()),
      GoRoute(path: '/attendance', builder: (_, __) => const AttendancePage()),
      GoRoute(
        path: '/attendance/marketing',
        builder: (_, __) => const MarketingAttendancePage(),
      ),
      GoRoute(
        path: '/attendance/history',
        builder: (_, __) => const AttendanceHistoryPage(),
      ),
      GoRoute(path: '/marketing', builder: (_, __) => const MarketingPage()),
      GoRoute(
        path: '/marketing/activities',
        builder: (_, __) => const ActivityListPage(),
      ),
      GoRoute(
        path: '/marketing/activities/new',
        builder: (_, __) => const ActivityFormPage(),
      ),
      GoRoute(
        path: '/marketing/activities/:id/edit',
        builder: (_, state) => ActivityFormPage(
          id: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      GoRoute(path: '/location', builder: (_, __) => const LocationPage()),
      GoRoute(path: '/office', builder: (_, __) => const OfficePage()),
      GoRoute(
        path: '/office/:module',
        builder: (_, state) =>
            OfficeDetailPage(module: state.pathParameters['module'] ?? ''),
      ),
      GoRoute(
        path: '/menu-unavailable',
        builder: (_, state) => MenuUnavailablePage(
          menuName: state.uri.queryParameters['menu'] ?? 'Menu',
        ),
      ),
      GoRoute(
        path: '/dev/kitchen-sink',
        builder: (_, __) => const KitchenSinkPage(),
      ),
    ],
    errorBuilder: (context, state) => MenuUnavailablePage(
      menuName: state.uri.toString(),
      isRouteError: true,
    ),
  );

  ref.onDispose(() {
    refresh.dispose();
    router.dispose();
  });

  return router;
});
