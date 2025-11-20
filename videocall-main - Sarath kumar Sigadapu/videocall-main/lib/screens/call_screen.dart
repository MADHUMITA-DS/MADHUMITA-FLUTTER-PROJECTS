import 'package:flutter/material.dart';
import '../services/agora_service.dart.dart';

class CallScreen extends StatefulWidget {
  const CallScreen({super.key});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  @override
  void initState() {
    super.initState();
    AgoraService.init().then((_) => AgoraService.joinChannel());
  }

  @override
  void dispose() {
    AgoraService.leaveChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Call')),
      body: const Center(
        child: Text('Video view will appear here'),
      ),
    );
  }
}
