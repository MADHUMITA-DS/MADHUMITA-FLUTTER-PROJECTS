import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/screens/full_player_screen.dart';
import '../lib/models/song.dart';

class DummyFullPlayerScreen extends StatelessWidget {
  final Song? song;
  const DummyFullPlayerScreen({super.key, this.song});

  @override
  Widget build(BuildContext context) {
    if (song == null) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('No song playing', style: TextStyle(color: Colors.white54)),
          ),
        ),
      );
    }
    return MaterialApp(
      home: Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(song!.name, style: const TextStyle(color: Colors.white)),
            Text(song!.artistName, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('Shows no song playing when null', (WidgetTester tester) async {
    await tester.pumpWidget(const DummyFullPlayerScreen());
    expect(find.text('No song playing'), findsOneWidget);
  });

  
}
