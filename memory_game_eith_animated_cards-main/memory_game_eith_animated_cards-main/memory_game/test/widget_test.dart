import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:memory_game/main.dart';

void main() {
  testWidgets('Memory game loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MemoryGameApp());

    // Verify that the title "Memory Game" appears in the AppBar.
    expect(find.text("Memory Game"), findsOneWidget);

    // Verify that the score text is shown.
    expect(find.textContaining("Score:"), findsOneWidget);

    // Verify that at least one card (with help icon) is visible.
    expect(find.byIcon(Icons.help), findsWidgets);
  });
}
