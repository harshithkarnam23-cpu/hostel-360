import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_360/main.dart';
import 'package:hostel_360/services/mess_token_verifier.dart';
import 'package:hostel_360/services/session_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpFrames(WidgetTester tester, [int count = 4]) async {
    for (int i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Full auth flow into Home hub, direct quick actions, services, and sign out',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Initial empty NetID state
    expect(find.text('Sign in with NetID'), findsOneWidget);
    expect(find.text('from'), findsOneWidget);
    expect(find.text('SRM Hostels'), findsOneWidget);

    final nextButton = find.widgetWithText(FilledButton, 'Next');
    expect(tester.widget<FilledButton>(nextButton).onPressed, isNull);

    // Non-existent NetID shows account not found
    await tester.enterText(find.byType(TextField), 'ab1234');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Account not found'), findsOneWidget);
    expect(tester.widget<FilledButton>(nextButton).onPressed, isNull);

    // Existing NetID tu0001 -> Next -> PasswordPage
    await tester.enterText(find.byType(TextField), 'tu0001');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    await tester.tap(nextButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 340));
    await tester.pump(const Duration(milliseconds: 460));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // Wrong password turns Hide red
    await tester.enterText(find.byType(TextField), 'wrongpass');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Wrong password'), findsOneWidget);

    // Correct password -> Sign in -> AppShell (lands on Home hub)
    await tester.enterText(find.byType(TextField), 'password1');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 1150));
    await pumpFrames(tester);

    // Home hub shows Today at a glance and All services upfront
    expect(find.text('Today at a glance'), findsOneWidget);
    expect(find.text('Hostel notices'), findsNothing);
    expect(find.text('2'), findsOneWidget);

    // Open Notifications full page from bell icon and close via top-left X
    await tester.tap(find.byTooltip('Notifications'));
    await pumpFrames(tester);
    expect(find.text('Notifications'), findsOneWidget);
    expect(
      find.text('Biometric roll call closes at 9:30 PM'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close notifications'));
    await pumpFrames(tester, 6);
    expect(find.text('Lunch Token'), findsOneWidget);
    expect(find.text('Attendance'), findsWidgets);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Meal Token'), findsOneWidget);
    expect(find.text('Mess Menu'), findsOneWidget);
    expect(find.text('Apply Leave'), findsOneWidget);
    expect(find.text('Gate Pass'), findsOneWidget);

    // Switch to Mess via bottom NavigationBar
    await tester.tap(find.text('Mess').last);
    await pumpFrames(tester);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('Paneer Butter Masala'), findsOneWidget);

    // Cycle to Tuesday using the right arrow button
    await tester.tap(find.byTooltip('Next day'));
    await pumpFrames(tester);
    expect(find.text('Tuesday'), findsOneWidget);
    expect(find.text('Mix Veg Curry'), findsOneWidget);

    // Tap bottom-right Token button and verify Token page opens
    await tester.tap(find.text('Token'));
    await pumpFrames(tester);
    expect(find.text('Generate QR Code'), findsOneWidget);
    await tester.tap(find.byTooltip('Close token'));
    await pumpFrames(tester);

    // Switch through Laundry, Leave, Attendance via bottom NavigationBar
    await tester.tap(find.text('Laundry').last);
    await pumpFrames(tester);
    expect(find.text('Paari Block'), findsOneWidget);
    expect(find.text('LB-204'), findsOneWidget);

    await tester.tap(find.text('Leave').last);
    await pumpFrames(tester);
    expect(find.text('Day Outing Pass'), findsOneWidget);
    await tester.drag(find.text('Student Name'), const Offset(0, -300));
    await pumpFrames(tester);
    expect(find.text('VERIFIED\nPASS'), findsOneWidget);

    await tester.tap(find.text('Attendance').last);
    await pumpFrames(tester);
    expect(find.text('Present in Hostel'), findsOneWidget);

    // Return to Home and open Profile from top-right tu avatar
    await tester.tap(find.text('Home').last);
    await pumpFrames(tester);
    await tester.tap(find.text('tu').first);
    await pumpFrames(tester);
    expect(find.text('tu0001'), findsOneWidget);
    expect(find.text('Paari Block'), findsOneWidget);
    expect(find.text('LB-204'), findsOneWidget);

    // Sign out clears persisted session and returns to NetIdPage
    expect(await SessionService.getLoggedInNetId(), 'tu0001');
    await tester.tap(find.text('Sign out'));
    await pumpFrames(tester);
    expect(find.text('Sign in with NetID'), findsOneWidget);
    expect(await SessionService.getLoggedInNetId(), isNull);
  });

  testWidgets('Saved session opens AppShell directly without re-login',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'logged_in_netid': 'tu0001'});
    final saved = await SessionService.getLoggedInNetId();
    await tester.pumpWidget(MyApp(initialNetId: saved));

    expect(find.text('Today at a glance'), findsOneWidget);
    expect(find.text('Lunch Token'), findsOneWidget);
    expect(find.text('Sign in with NetID'), findsNothing);
  });

  testWidgets('NetIdPage and PasswordPage render cleanly in light theme',
      (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const MyApp());
    expect(find.text('Sign in with NetID'), findsOneWidget);
  });

  testWidgets('All tabs render without pixel overflow on narrow 360x780 phone',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'logged_in_netid': 'tu0001'});
    final saved = await SessionService.getLoggedInNetId();
    await tester.pumpWidget(MyApp(initialNetId: saved));
    await pumpFrames(tester);

    for (final tab in ['Mess', 'Laundry', 'Leave', 'Attendance', 'Home']) {
      await tester.tap(find.text(tab).last);
      await pumpFrames(tester);
    }
  });

  test('Only current 30-second QR payload is valid', () {
    MessTokenVerifier.resetTrackingForTest();
    final t0 = DateTime.utc(2026, 12, 8, 12, 0, 0);

    final qr1 = MessTokenVerifier.buildSignedPayload(
      netId: 'tu0001',
      name: 'Harshith Kumar',
      regNo: 'RA2211003010304',
      hostel: 'Paari Block',
      room: '304',
      mess: 'Veg / Non-Veg',
      day: 'Monday',
      meal: 'Lunch',
      time: '12:15 – 2:15 PM',
      epoch: 1,
      issuedAt: t0,
    );

    // Valid at +10s
    expect(
      MessTokenVerifier.verify(
        qr1,
        now: t0.add(const Duration(seconds: 10)),
      ).valid,
      isTrue,
    );

    // Expired at +31s
    expect(
      MessTokenVerifier.verify(
        qr1,
        now: t0.add(const Duration(seconds: 31)),
      ).valid,
      isFalse,
    );

    // Issuing a newer epoch immediately invalidates the old QR even within 30s
    final qr2 = MessTokenVerifier.buildSignedPayload(
      netId: 'tu0001',
      name: 'Harshith Kumar',
      regNo: 'RA2211003010304',
      hostel: 'Paari Block',
      room: '304',
      mess: 'Veg / Non-Veg',
      day: 'Monday',
      meal: 'Lunch',
      time: '12:15 – 2:15 PM',
      epoch: 2,
      issuedAt: t0.add(const Duration(seconds: 15)),
    );

    expect(
      MessTokenVerifier.verify(
        qr1,
        now: t0.add(const Duration(seconds: 16)),
      ).valid,
      isFalse,
    );
    expect(
      MessTokenVerifier.verify(
        qr2,
        now: t0.add(const Duration(seconds: 16)),
      ).valid,
      isTrue,
    );

    // Tampered payload fails signature check
    expect(
      MessTokenVerifier.verify(
        qr2.replaceFirst('"304"', '"999"'),
        now: t0.add(const Duration(seconds: 16)),
      ).valid,
      isFalse,
    );
  });
}
