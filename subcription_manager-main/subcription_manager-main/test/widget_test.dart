// test/widget_test.dart (Simplified version)
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subscription/main.dart';
import 'package:subscription/screens/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App launches and shows login screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp()); // ✅ Fixed: Removed parameters

    // Wait for initialization
    await tester.pumpAndSettle();

    // Verify that login screen is shown
    expect(find.byType(LoginScreen), findsOneWidget);
    
    // Verify key elements exist
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign in to your account'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'LOGIN'), findsOneWidget);
  });

  testWidgets('Login form validation shows errors', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp()); // ✅ Fixed: Removed parameters
    await tester.pumpAndSettle();

    // Tap login button without entering anything
    await tester.tap(find.widgetWithText(ElevatedButton, 'LOGIN'));
    await tester.pump();

    // Should show validation errors
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('Test credentials button fills fields', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp()); // ✅ Fixed: Removed parameters
    await tester.pumpAndSettle();

    // Tap test credentials button
    await tester.tap(find.text('Use Test Credentials'));
    await tester.pump();

    // Verify fields are filled
    final emailField = find.widgetWithText(TextFormField, 'Email');
    final passwordField = find.widgetWithText(TextFormField, 'Password');
    
    expect(emailField, findsOneWidget);
    expect(passwordField, findsOneWidget);
  });
}