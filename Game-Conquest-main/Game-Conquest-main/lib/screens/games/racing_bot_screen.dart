import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class RacingBotScreen extends StatefulWidget {
  @override
  _RacingBotScreenState createState() => _RacingBotScreenState();
}

class _RacingBotScreenState extends State<RacingBotScreen> {
  static const int trackLength = 10;
  int playerPosition = 0;
  int botPosition = 0;
  bool gameOver = false;
  String message = '';
  Timer? botTimer;

  @override
  void initState() {
    super.initState();
    startBot();
  }

  void startBot() {
    botTimer = Timer.periodic(Duration(milliseconds: 500), (timer) {
      if (!gameOver) {
        setState(() {
          botPosition += Random().nextBool() ? 1 : 0;
          if (botPosition >= trackLength - 1) {
            botPosition = trackLength - 1;
            gameOver = true;
            message = 'Bot wins!';
            botTimer?.cancel();
          }
        });
      }
    });
  }

  void movePlayer() {
    if (!gameOver) {
      setState(() {
        playerPosition++;
        if (playerPosition >= trackLength - 1) {
          playerPosition = trackLength - 1;
          gameOver = true;
          message = 'You win!';
          botTimer?.cancel();
        }
      });
    }
  }

  void resetGame() {
    setState(() {
      playerPosition = 0;
      botPosition = 0;
      gameOver = false;
      message = '';
    });
    botTimer?.cancel();
    startBot();
  }

  Widget buildTrack(int position, Color color, String label) {
    return Row(
      children: List.generate(trackLength, (i) {
        return Container(
          width: 30,
          height: 30,
          margin: EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: i == position ? color : Colors.grey[300],
            border: Border.all(color: Colors.black),
          ),
          child: i == position
              ? Center(child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)))
              : null,
        );
      }),
    );
  }

  @override
  void dispose() {
    botTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Racing Bot Game')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Player', style: TextStyle(fontSize: 18)),
            buildTrack(playerPosition, Colors.blue, 'P'),
            SizedBox(height: 20),
            Text('Bot', style: TextStyle(fontSize: 18)),
            buildTrack(botPosition, Colors.red, 'B'),
            SizedBox(height: 40),
            if (!gameOver)
              ElevatedButton(
                onPressed: movePlayer,
                child: Text('Move Forward'),
              ),
            if (gameOver)
              Column(
                children: [
                  Text(message, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: resetGame,
                    child: Text('Restart'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}