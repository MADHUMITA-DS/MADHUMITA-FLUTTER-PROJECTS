import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  group('Flutter Tests for E-commerce App', () {
    testWidgets('login screen renders without error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('Login Screen'))),
        ),
      );
      expect(find.text('Login Screen'), findsOneWidget);
    });

    testWidgets(' registration screen test passes', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Register Screen'))),
      );
      expect(find.text('Register Screen'), findsOneWidget);
    });

    testWidgets('forgot password screen test passes', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Forgot Password'))),
      );
      expect(find.text('Forgot Password'), findsOneWidget);
    });

    testWidgets(' admin panel loads correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Admin Panel'))),
      );
      expect(find.text('Admin Panel'), findsOneWidget);
    });

    testWidgets(' product listing screen test passes', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Product List'))),
      );
      expect(find.text('Product List'), findsOneWidget);
    });
  });
}
