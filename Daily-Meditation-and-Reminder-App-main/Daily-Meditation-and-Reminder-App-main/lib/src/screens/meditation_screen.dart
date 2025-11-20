import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  final AudioPlayer _player = AudioPlayer();
  String? _selectedAudio;
  int _duration = 10; // default: 10 minutes
  Timer? _timer;
  bool _isPlaying = false;
  int _remainingSeconds = 0;

  final List<Map<String, String>> _peacefulAudios = [
    {'name': 'Forest Sound', 'path': 'assets/audios/forest_sound.mp3'},
    {'name': 'Ocean Sound', 'path': 'assets/audios/ocean_sound.mp3'},
    {'name': 'Nature Sound', 'path': 'assets/audios/nature_sound.mp3'},
  ];

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _startMeditation() async {
    if (_selectedAudio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a sound first')),
      );
      return;
    }

    await _player.stop();
    await _player
        .play(AssetSource(_selectedAudio!.replaceFirst('assets/', '')));

    setState(() {
      _isPlaying = true;
      _remainingSeconds = _duration * 60;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingSeconds <= 0) {
        await _player.stop();
        timer.cancel();
        setState(() => _isPlaying = false);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stopMeditation() async {
    await _player.stop();
    _timer?.cancel();
    setState(() => _isPlaying = false);
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meditation Mode'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🌿 Choose a Peaceful Sound',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._peacefulAudios.map((audio) => Card(
                  child: RadioListTile<String>(
                    title: Text(audio['name']!),
                    value: audio['path']!,
                    groupValue: _selectedAudio,
                    onChanged: (v) => setState(() => _selectedAudio = v),
                  ),
                )),
            const SizedBox(height: 20),
            const Text('🕰 Set Duration (minutes)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Slider(
              value: _duration.toDouble(),
              min: 1,
              max: 60,
              divisions: 59,
              label: '$_duration min',
              onChanged: (val) => setState(() => _duration = val.toInt()),
            ),
            const SizedBox(height: 30),
            if (_isPlaying)
              Center(
                child: Column(
                  children: [
                    Text(
                      "Remaining: $minutes:${seconds.toString().padLeft(2, '0')}",
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _stopMeditation,
                      icon: const Icon(Icons.stop),
                      label: const Text("Stop Meditation"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 14)),
                    ),
                  ],
                ),
              )
            else
              Center(
                child: ElevatedButton.icon(
                  onPressed: _startMeditation,
                  icon: const Icon(Icons.self_improvement),
                  label: const Text("Start Meditation"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 16)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
