import 'package:employee/features/kitchen_sink/presentation/kitchen_sink_page.dart';
import 'package:employee/features/marketing/presentation/marketing_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('kitchen sink shows every atom at 390x844', (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const KitchenSinkPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(KitchenSinkPage),
      matchesGoldenFile('goldens/kitchen_sink_390x844.png'),
    );
  });

  testWidgets('e-Marketing workspace at 390x844', (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const MarketingPage()));
    await tester.pumpAndSettle();
    expect(find.text('e-Marketing'), findsOneWidget);
    expect(find.text('Marketing Applications'), findsOneWidget);
    expect(find.text('Aktivitas'), findsOneWidget);
    await expectLater(
      find.byType(MarketingPage),
      matchesGoldenFile('goldens/marketing_390x844.png'),
    );
  });
}
