import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'provider.dart';

class MultiplayerScreen extends StatelessWidget {
  const MultiplayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final gameSettings = Provider.of<GameSettings>(context);
    final isOnline = gameSettings.isOnline;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multiplayer Lobby'),
        backgroundColor: Colors.deepPurple,
        actions: [
          if (!isOnline)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.signal_wifi_off, color: Colors.red),
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isOnline)
                const Text(
                  'You are offline. Please connect to the internet to play multiplayer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.redAccent, fontSize: 16),
                ),
              if (isOnline) ...[
                const Text(
                  'Lobby Code: 1A2B3C',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: '1A2B3C'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Lobby code copied!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Code'),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Waiting for an opponent to join...',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    chatProvider.sendMessage(
                      'Hello! I\'m in the lobby. Join me?',
                      'You',
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Message sent to the chat!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Text('Send Chat Message'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
