import 'package:employee/app.dart';
import 'package:employee/features/auth/presentation/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

Future<void> _boot(WidgetTester tester) async {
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
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<void> _signIn(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.enterText(find.byType(TextField).first, email);
  await tester.enterText(find.byType(TextField).last, password);
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);
  setUp(mockConnectivity);

  testWidgets('demo login opens the dashboard and shows the menu grid',
      (tester) async {
    await _boot(tester);
    expect(find.text('Login'), findsOneWidget);

    await _signIn(
      tester,
      email: 'kresno@talisman.co.id',
      password: 'secret',
    );

    expect(find.text('Executive Menu'), findsOneWidget);
    expect(find.text('e-Marketing'), findsWidgets);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('signing in as David never shows Kresno', (tester) async {
    await _boot(tester);

    await _signIn(
      tester,
      email: 'david.adrianus@talisman.co.id',
      password: '2452355',
    );

    expect(find.text('Executive Menu'), findsOneWidget);
    expect(find.text('David'), findsOneWidget);
    expect(find.text('Kresno'), findsNothing);

    // Profile must describe the same account.
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('David Adrianus'), findsOneWidget);
    expect(find.text('david.adrianus@talisman.co.id'), findsOneWidget);
    expect(find.text('kresno@talisman.co.id'), findsNothing);
    expect(find.text('Kresno Adi Nugroho'), findsNothing);
  });

  testWidgets('signing in as Puji shows Puji', (tester) async {
    await _boot(tester);

    await _signIn(
      tester,
      email: 'puji@talisman.co.id',
      password: '12345',
    );

    expect(find.text('Puji'), findsOneWidget);
    expect(find.text('Kresno'), findsNothing);
  });

  testWidgets('wrong password keeps the user on the login screen',
      (tester) async {
    await _boot(tester);

    await _signIn(tester, email: 'not-an-email', password: 'x');

    expect(find.text('Login Failed'), findsOneWidget);
    expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);
  });
}
