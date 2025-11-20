import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../models/song_model.dart';

class AudioPlayerProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isVideoMode = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  List<Song> _queue = [];

  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isVideoMode => _isVideoMode;
  Duration get position => _position;
  Duration get duration => _duration;
  List<Song> get queue => _queue;

  AudioPlayerProvider() {
    _initializeAudioSession();
    _setupAudioPlayerListeners();
  }

  Future<void> _initializeAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(
      AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.allowBluetooth |
            AVAudioSessionCategoryOptions.allowBluetoothA2dp |
            AVAudioSessionCategoryOptions.defaultToSpeaker,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        avAudioSessionRouteSharingPolicy:
            AVAudioSessionRouteSharingPolicy.defaultPolicy,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
        androidAudioAttributes: const AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: true,
      ),
    );
  }

  void _setupAudioPlayerListeners() {
    _audioPlayer.positionStream.listen((position) {
      _position = position;
      notifyListeners();
    });

    _audioPlayer.durationStream.listen((duration) {
      _duration = duration ?? Duration.zero;
      notifyListeners();
    });

    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });

    _audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        nextSong();
      }
    });
  }

  Future<void> playSong(Song song) async {
    _currentSong = song;
    _isVideoMode = false;
    try {
      await _audioPlayer.setUrl(song.audioUrl);
      await _audioPlayer.play();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error playing song: $e');
      }
    }
  }

  void togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
    notifyListeners();
  }

  void seek(Duration position) {
    _audioPlayer.seek(position);
  }

  void toggleVideoMode() {
    if (_currentSong?.videoUrl != null) {
      _isVideoMode = !_isVideoMode;
      if (_isVideoMode) {
        _audioPlayer.pause();
      } else {
        _audioPlayer.play();
      }
      notifyListeners();
    }
  }

  void setQueue(List<Song> songs) {
    _queue = songs;
    notifyListeners();
  }

  void nextSong() {
    if (_queue.isNotEmpty && _currentSong != null) {
      final currentIndex = _queue.indexWhere(
        (song) => song.id == _currentSong!.id,
      );
      if (currentIndex < _queue.length - 1) {
        playSong(_queue[currentIndex + 1]);
      }
    }
  }

  void previousSong() {
    if (_queue.isNotEmpty && _currentSong != null) {
      final currentIndex = _queue.indexWhere(
        (song) => song.id == _currentSong!.id,
      );
      if (currentIndex > 0) {
        playSong(_queue[currentIndex - 1]);
      }
    }
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    _isPlaying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
