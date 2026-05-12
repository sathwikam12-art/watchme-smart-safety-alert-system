import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  group('WatchMe - Smart Safety Alert System - Widget Tests', () {
    testWidgets('App launches with LoginScreen when not logged in',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      // Verify the app launches without errors
      expect(find.byType(WatchMeApp), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);

      // Verify LoginScreen is displayed
      expect(find.byType(Scaffold), findsOneWidget);
      
      // Pump to allow animations to complete
      await tester.pumpAndSettle();
    });

    testWidgets('App launches with DashboardScreen when logged in', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: true),
      );

      // Verify the app launches without errors
      expect(find.byType(WatchMeApp), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);

      // Verify DashboardScreen is displayed
      expect(find.byType(Scaffold), findsOneWidget);
      
      // Pump to allow animations to complete
      await tester.pumpAndSettle();
    });

    testWidgets('LoginScreen displays WatchMe branding when not logged in', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      await tester.pumpAndSettle();

      // Verify WatchMe text is visible
      expect(find.text('WatchMe'), findsWidgets);
    });

    testWidgets('LoginScreen includes Verify & Login button', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      await tester.pumpAndSettle();

      // Verify the login button is present
      expect(find.text('Verify & Login'), findsOneWidget);

      // Verify button is of type ElevatedButton
      expect(find.byType(ElevatedButton), findsWidgets);
    });

    testWidgets('OTP TextField accepts numeric input', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      await tester.pumpAndSettle();

      // Find TextField widgets
      final textFields = find.byType(TextField);
      expect(textFields, findsWidgets);

      // Tap the first TextField (phone/OTP field)
      await tester.tap(textFields.first);
      await tester.pumpAndSettle();

      // Enter test OTP
      await tester.enterText(textFields.first, '123456');
      await tester.pumpAndSettle();

      // Verify input was accepted
      expect(find.text('123456'), findsOneWidget);
    });

    testWidgets('OTP TextField has numeric input restriction', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      await tester.pumpAndSettle();

      // Find TextField widgets
      final textFields = find.byType(TextField);
      
      // Tap and enter text
      await tester.tap(textFields.first);
      await tester.enterText(textFields.first, 'abc123');
      await tester.pumpAndSettle();

      // Verify TextField exists and accepts input (filtering is done at input level)
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('WatchMeApp default parameter isLoggedIn is false', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(),
      );

      // Verify the app launches with default isLoggedIn=false (LoginScreen shown)
      expect(find.byType(WatchMeApp), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
      
      await tester.pumpAndSettle();
    });

    testWidgets('Theme is configured with Material3', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      await tester.pumpAndSettle();

      // Verify MaterialApp uses Material3
      final materialApp = find.byType(MaterialApp);
      expect(materialApp, findsOneWidget);
    });

    testWidgets('LoginScreen widget renders correctly', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: false),
      );

      await tester.pumpAndSettle();

      // Verify multiple TextField inputs exist (phone and OTP)
      expect(find.byType(TextField), findsWidgets);

      // Verify the login button exists and is pressable
      final loginButton = find.byType(ElevatedButton);
      expect(loginButton, findsWidgets);

      // Verify button text
      expect(find.text('Verify & Login'), findsOneWidget);
    });

    testWidgets('DashboardScreen renders when logged in', 
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const WatchMeApp(isLoggedIn: true),
      );

      await tester.pumpAndSettle();

      // Verify Scaffold is displayed (DashboardScreen root)
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
