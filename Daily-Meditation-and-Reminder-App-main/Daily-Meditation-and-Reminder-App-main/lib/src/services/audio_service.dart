import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  /// Plays sound from bundled assets (inside assets/audios/)
  static Future<void> playBundled(String fileName) async {
    await _player.stop();
    await _player.play(AssetSource('audios/$fileName.mp3'));
  }

  /// Plays sound from res/raw/ (for preview + reminder)
  static Future<void> playRaw(String resName) async {
    await _player.stop();
    // On Android, res/raw files are accessible via RawResourceAndroidNotificationSound
    // But audioplayers cannot access them directly, so fallback to assets version
    await _player.play(AssetSource('audios/$resName.mp3'));
  }

  /// Plays sound from a picked file (custom path)
  static Future<void> playFile(String path) async {
    await _player.stop();
    await _player.play(DeviceFileSource(path));
  }

  static Future<void> stop() async {
    await _player.stop();
  }
}
