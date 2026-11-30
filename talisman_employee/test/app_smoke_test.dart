import 'package:employee/app.dart';
import 'package:employee/features/auth/presentation/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('splash hands over to login when there is no session',
      (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionStoreProvider.overrideWithValue(FakeSessionStore()),
        ],
        child: const EmployeeApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Talisman'), findsOneWidget);
    expect(find.text('Preparing workspace...'), findsOneWidget);
    expect(find.text('© 2026 PT. Talisman Insurance Brokers'), findsOneWidget);

    // 2.5 s splash + 2.3 s progress animation
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Employee Mobile Portal'), findsOneWidget);
  });
}
