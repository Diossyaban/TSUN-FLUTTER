import 'package:employee/features/office/presentation/office_page.dart';
import 'package:employee/features/profile/presentation/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('profile lists the approval hierarchy', (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const ProfilePage()));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Approval Hierarchy'), findsOneWidget);
    expect(find.text('USERNAME'), findsOneWidget);
    expect(find.text('EMPLOYEE ID'), findsOneWidget);
    expect(find.text('DIVISION'), findsOneWidget);

    await expectLater(
      find.byType(ProfilePage),
      matchesGoldenFile('goldens/profile_390x844.png'),
    );
  });

  testWidgets('T-Office renders five boards with legacy counts',
      (tester) async {
    useIphone14(tester);
    await tester.pumpWidget(harness(const OfficePage()));
    await tester.pumpAndSettle();

    expect(find.text('T-Office'), findsOneWidget);
    expect(find.text('e-Letter'), findsOneWidget);
    expect(find.text('41'), findsOneWidget);
    expect(find.text('View Details'), findsNWidgets(5));
    expect(find.text('There is nothing for now'), findsWidgets);

    await expectLater(
      find.byType(OfficePage),
      matchesGoldenFile('goldens/office_390x844.png'),
    );
  });
}
