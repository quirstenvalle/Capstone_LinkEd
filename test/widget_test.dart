import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/main.dart';

void main() {
  testWidgets('App opens a single role-detecting login screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(LoginPage), findsOneWidget);
    expect(
      find.text(
        "One sign-in — we automatically identify your Student or Tutor account.",
      ),
      findsOneWidget,
    );
    expect(find.text("I'm a Student"), findsNothing);
    expect(find.text("I'm a Tutor"), findsNothing);
    expect(find.text("Sign In as Student"), findsNothing);
    expect(find.text("Sign In as Tutor"), findsNothing);
  });

  testWidgets('Log In opens the shared role-detecting login design', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: GetStartedPage()));
    await tester.ensureVisible(find.text("Log In"));
    await tester.tap(find.text("Log In"));
    await tester.pumpAndSettle();

    expect(find.text("LearnNow"), findsOneWidget);
    expect(find.text("Welcome Back"), findsOneWidget);
    expect(find.text("Email Address"), findsOneWidget);
    expect(
      find.text(
        "One sign-in — we automatically identify your Student or Tutor account.",
      ),
      findsOneWidget,
    );
    expect(find.text("Sign In as Student"), findsNothing);
    expect(find.text("Sign In as Tutor"), findsNothing);
  });

  testWidgets('Login matches the reference mobile screen proportions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 814);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(
      tester.getSize(find.byKey(const ValueKey("login-header"))).height,
      206,
    );
    expect(tester.getTopLeft(find.text("Welcome Back")).dy, closeTo(134, 1));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey("login-card"))).dy,
      closeTo(220, 1),
    );
    expect(tester.getTopLeft(find.text("Sign In").first).dy, closeTo(244, 1));
  });

  testWidgets('Login uses the reference color palette', (
    WidgetTester tester,
  ) async {
    const primary = primaryColor;
    const background = backgroundColor;

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, background);

    final header = tester.widget<Container>(
      find.byKey(const ValueKey("login-header")),
    );
    final headerDecoration = header.decoration! as BoxDecoration;
    expect((headerDecoration.gradient! as LinearGradient).colors, [
      primaryDarkColor,
      primaryColor,
    ]);
    expect(tester.widget<Icon>(find.byIcon(Icons.school).first).color, primary);

    final notice = tester.widget<Container>(
      find.byKey(const ValueKey("login-role-notice")),
    );
    expect(
      (notice.decoration! as BoxDecoration).color,
      const Color(0xFFE8ECFF),
    );
    expect(
      tester
          .widget<Text>(
            find.text(
              "One sign-in — we automatically identify your Student or Tutor account.",
            ),
          )
          .style
          ?.color,
      primary,
    );

    final emailField = tester.widget<TextField>(find.byType(TextField).first);
    final emailDecoration = emailField.decoration!;
    expect(emailDecoration.fillColor, Colors.white);
    expect(emailDecoration.hintStyle?.color, textSecondaryColor);
    expect(
      (emailDecoration.enabledBorder! as OutlineInputBorder).borderSide.color,
      borderColor,
    );
    expect(
      tester.widget<Text>(find.text("Sign In").first).style?.color,
      textPrimaryColor,
    );
    final signInButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, "Sign In"),
    );
    expect(signInButton.style?.backgroundColor?.resolve({}), primary);

    final loginTheme = tester.widget<Theme>(find.byType(Theme).last);
    expect(loginTheme.data.colorScheme.primary, primaryColor);
    expect(loginTheme.data.colorScheme.secondary, accentColor);
    expect(loginTheme.data.colorScheme.surface, surfaceColor);
    expect(loginTheme.data.colorScheme.onSurface, textPrimaryColor);
    expect(loginTheme.data.colorScheme.onSurfaceVariant, textSecondaryColor);
    expect(loginTheme.data.colorScheme.outline, borderColor);
  });

  testWidgets('Login does not claim success without authentication', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.enterText(find.byType(TextField).first, "student@example.com");
    await tester.enterText(find.byType(TextField).at(1), "password123");
    final signInButton = find.widgetWithText(ElevatedButton, "Sign In");
    await tester.ensureVisible(signInButton);
    await tester.pumpAndSettle();
    await tester.tap(signInButton);
    await tester.pump();

    expect(
      find.textContaining("not connected to an account service"),
      findsOneWidget,
    );
    expect(find.byType(Dashboard), findsNothing);
  });

  testWidgets('Home content adapts to the student and tutor Figma screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: HomePage())),
    );
    expect(find.text('WEEKLY LEARNING GOAL'), findsOneWidget);
    expect(find.text('My Classes'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: HomePage(userRole: 'tutor')),
      ),
    );
    expect(find.text('Weekly Earnings'), findsOneWidget);
    expect(find.text('My Classes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard navigation adapts to phone and desktop widths', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Dashboard(userName: 'Maria', userRole: 'student'),
      ),
    );
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.search).first);
    await tester.pumpAndSettle();
    expect(find.text('Search Tutors'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.calendar_month).first);
    await tester.pumpAndSettle();
    expect(find.text('Your Sessions'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(768, 1024);
    await tester.pumpWidget(
      const MaterialApp(
        home: Dashboard(userName: 'Maria', userRole: 'student'),
      ),
    );
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpWidget(
      const MaterialApp(
        home: Dashboard(userName: 'Maria', userRole: 'student'),
      ),
    );
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search Tutors'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile content reflects the authenticated user role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    expect(find.text('Maria Clara'), findsOneWidget);
    expect(find.text('Weekly Study Activity'), findsOneWidget);
    expect(find.text('GCash •••• 4821'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: ProfilePage(userRole: 'tutor')),
    );
    expect(find.text('Juan Dela Cruz'), findsOneWidget);
    expect(find.text('Available Payout'), findsOneWidget);
    expect(find.text('Payout & Availability'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
