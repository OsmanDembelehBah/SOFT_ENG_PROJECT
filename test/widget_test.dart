import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transit_flow_project/data/bike_catalog.dart';
import 'package:transit_flow_project/main.dart';
import 'package:transit_flow_project/services/auth_service.dart';

void main() {
  testWidgets(
      'TransitFlowApp boots, shows redesigned AuthScreen, signs in, and renders SVG Bike Catalog',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TransitFlowApp());
    expect(find.text('Freetown & Urban Centres • Sierra Leone'), findsOneWidget);

    // Wait for SplashScreen bootstrap timers to navigate to OnboardingScreen
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Skip onboarding to AuthScreen
    expect(find.text('Skip to Sign In'), findsOneWidget);
    await tester.tap(find.text('Skip to Sign In'));
    await tester.pumpAndSettle();

    // Verify clean Login UI without Saved Union Accounts
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Saved Union Accounts'), findsNothing);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Or Continue With'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.byType(SvgPicture), findsWidgets);

    // Check Sign Up flow has Individual Photo Upload section
    final signUpLink = find.text('Sign Up');
    await tester.ensureVisible(signUpLink);
    await tester.tap(signUpLink);
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Individual Photo'), findsOneWidget);

    // Switch back to Login and sign in with R001 / password123
    final backToLogin = find.text('Login');
    await tester.ensureVisible(backToLogin);
    await tester.tap(backToLogin);
    await tester.pumpAndSettle();

    final loginBtn = find.widgetWithText(ElevatedButton, 'Login');
    expect(loginBtn, findsOneWidget);
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    // Verify HomeShell with Rider dashboard and Motorcycle Types section
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Direct Union Payments'), findsOneWidget);
    expect(find.text('Motorcycle Types'), findsOneWidget);
    expect(find.byType(SvgPicture), findsWidgets);

    // Navigate to full Bikes & Fleet Specs catalog
    final viewAllBtn = find.text('View All (84)');
    await tester.ensureVisible(viewAllBtn);
    await tester.tap(viewAllBtn);
    await tester.pumpAndSettle();

    expect(find.text('Bike Types (6)'), findsOneWidget);
    expect(find.text('Fleet Specs (84)'), findsOneWidget);
    for (final spec in BikeCatalog.bikeTypes.take(2)) {
      expect(find.text(spec.model), findsOneWidget);
    }

    // Switch to Fleet Specs (84) tab
    await tester.tap(find.text('Fleet Specs (84)'));
    await tester.pumpAndSettle();
    expect(find.text(BikeCatalog.fleetSpecs.first.code), findsOneWidget);
  });

  test('Seeded rider sign-in works with R001, BKE-101, and email-style query', () async {
    final auth = AuthService();

    final byCode = await auth.signInWithCredentials(
      query: 'R001',
      password: 'password123',
      usePlaceholderAvatar: true,
    );
    expect(byCode['success'], isTrue);
    expect(auth.currentRider?.riderCode, 'R001');
    expect(auth.currentProfile?.avatarUrl, isNull);

    auth.signOut();
    expect(auth.isAuthenticated, isFalse);

    final byEmail = await auth.signInWithCredentials(
      query: 'r001@transitflow.sl',
      password: 'password123',
    );
    expect(byEmail['success'], isTrue);
    expect(auth.currentRider?.riderCode, 'R001');

    auth.signOut();

    final byPlate = await auth.signInWithCredentials(
      query: 'BKE-101',
      password: 'password123',
      customAvatarUrl: BikeCatalog.riderPortraitPresets[1]['url'],
    );
    expect(byPlate['success'], isTrue);
    expect(auth.currentBike?.plateNumber, 'BKE-101');
    expect(auth.currentProfile?.avatarUrl, BikeCatalog.riderPortraitPresets[1]['url']);
  });
}
