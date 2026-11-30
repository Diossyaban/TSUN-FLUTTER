import 'package:employee/features/dashboard/presentation/dashboard_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);
  setUp(mockConnectivity);

  testWidgets('dashboard renders the full composition at 390x844',
      (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const DashboardPage()));
    await tester.pumpAndSettle();

    expect(find.text('Executive Menu'), findsOneWidget);
    expect(find.text('Our Global Networks'), findsOneWidget);
    expect(find.text('Connect with Us'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Copilot'), findsOneWidget);

    await expectLater(
      find.byType(DashboardPage),
      matchesGoldenFile('goldens/dashboard_390x844.png'),
    );
  });

  testWidgets('dashboard does not overflow at 320px', (tester) async {
    useSmallAndroid(tester);
    await tester.pumpWidget(harness(const DashboardPage()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('no full-screen blur passes are mounted by default',
      (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const DashboardPage()));
    await tester.pumpAndSettle();

    // Glass surfaces fall back to a translucent gradient (AppEffects), so the
    // dashboard must not schedule a BackdropFilter/ImageFiltered per card.
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
  });
}
