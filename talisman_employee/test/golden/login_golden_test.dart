import 'package:employee/features/auth/presentation/login_page.dart';
import 'package:employee/features/auth/presentation/widgets/brand_lockup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('login renders 1:1 at 390x844', (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('Talisman'), findsOneWidget);
    expect(find.text('PT. Talisman Insurance Brokers'), findsNWidgets(2));
    expect(find.text('Employee Mobile Portal'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(BrandLockup), findsOneWidget);

    await expectLater(
      find.byType(LoginPage),
      matchesGoldenFile('goldens/login_390x844.png'),
    );
  });

  testWidgets('login keeps its layout at 320x720', (tester) async {
    useSmallAndroid(tester);
    await tester.pumpWidget(harness(const LoginPage()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
