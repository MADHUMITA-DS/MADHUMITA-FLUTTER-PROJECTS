import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:music/main.dart'; // ⚠️ make sure "music" matches your pubspec.yaml name

void main() {
  testWidgets('HomeScreen loads 4 tracks after URL entered and button tapped',
      (WidgetTester tester) async {
    // Load app
    await tester.pumpWidget(MyApp());

    // Verify input & button exist
    expect(find.byKey(Key('playlistInput')), findsOneWidget);
    expect(find.byKey(Key('fetchButton')), findsOneWidget);

    // Enter a sample playlist URL
    await tester.enterText(
        find.byKey(Key('playlistInput')), 'https://spotify.com/sample');
    await tester.pump(); // rebuild

    // Confirm entered text is in the TextField
    expect(find.text('https://spotify.com/sample'), findsOneWidget);

    // Tap fetch button
    await tester.tap(find.byKey(Key('fetchButton')));
    await tester.pumpAndSettle(); // wait for rebuild + animation

    // Expect exactly 4 ListTiles (dummy tracks)
    expect(find.byType(ListTile), findsNWidgets(4));
  });
}
