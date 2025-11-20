import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;
import '../models/track.dart';

class AudioService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final String backendBase;

  Track? _currentTrack;
  bool _isPlaying = false;

  Track? get currentTrack => _currentTrack;
  bool get isPlaying => _isPlaying;

  AudioService({required this.backendBase});

  /// Loads a track from YouTube via backend, plays it, and returns the Track object.
  Future<Track?> loadAndPlayFromYouTube(String youtubeUrl) async {
    try {
      // Stop any currently playing track
      await _player.stop();

      // Call your Flask backend to get the audio URL
      final response = await http.post(
        Uri.parse('$backendBase/get_audio_url'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"url": youtubeUrl}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Create a Track object
        final track = Track(
          id: youtubeUrl.split("v=").last, // Use YouTube video ID
          title: data['title'] ?? 'Unknown',
          url: data['audio_url'],
          artist: 'YouTube',
        );

        // Set current track and play
        _currentTrack = track;
        await _player.setUrl(track.url!);
        await _player.play();

        _isPlaying = true;
        notifyListeners();
        debugPrint("✅ Playing: ${track.title}");

        return track; // Return the loaded track for navigation
      } else {
        debugPrint("❌ Backend error: ${response.body}");
        return null;
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
      return null;
    }
  }

  /// Pause current track
  Future<void> pause() async {
    await _player.pause();
    _isPlaying = false;
    notifyListeners();
  }

  /// Resume current track
  Future<void> resume() async {
    await _player.play();
    _isPlaying = true;
    notifyListeners();
  }

  /// Stop current track
  Future<void> stop() async {
    await _player.stop();
    _currentTrack = null;
    _isPlaying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
