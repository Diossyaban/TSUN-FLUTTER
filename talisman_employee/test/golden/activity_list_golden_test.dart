import 'package:employee/features/marketing/presentation/activity_list_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('activity list shows the ten detail rows and badges',
      (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const ActivityListPage()));
    await tester.pumpAndSettle();

    expect(find.text('Marketing Activity'), findsOneWidget);
    expect(find.text('Total Activities'), findsOneWidget);
    expect(find.text('3'), findsOneWidget); // seeded activity total
    expect(find.text('Estimated Premium'), findsNWidgets(3));
    expect(find.text('IDR 1.250.000.000'), findsOneWidget);
    expect(find.text('Brokerage'), findsNWidgets(3));
    expect(find.text('Closing Possibility'), findsNWidgets(3));
    expect(find.text('Effective Date'), findsNWidgets(3));

    await expectLater(
      find.byType(ActivityListPage),
      matchesGoldenFile('goldens/activity_list_390x844.png'),
    );
  });
}
