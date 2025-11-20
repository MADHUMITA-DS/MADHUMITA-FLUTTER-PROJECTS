// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import 'call_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _channelController = TextEditingController(text: AppConfig.defaultChannel);

  @override
  void dispose() {
    _channelController.dispose();
    super.dispose();
  }

  void _join() {
    final channel = _channelController.text.trim();
    if (channel.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a channel name')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CallScreen()
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Call Home')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _channelController,
              decoration: const InputDecoration(labelText: 'Channel name'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _join,
              icon: const Icon(Icons.video_call),
              label: const Text('Join Call'),
            ),
          ],
        ),
      ),
    );
  }
}
