import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import '../models/genre.dart';
import '../services/api_service.dart';

class MusicProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<Genre> _genres = [];
  List<Song> _songs = [];
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Set<String> _favorites = {};

  List<Genre> get genres => _genres;
  List<Song> get songs => _songs;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get duration => _duration;
  Duration get position => _position;
  Set<String> get favorites => _favorites;

  MusicProvider() {
    _initAudioPlayer();
  }

  void _initAudioPlayer() {
    _audioPlayer.onDurationChanged.listen((d) {
      _duration = d;
      notifyListeners();
    });

    _audioPlayer.onPositionChanged.listen((p) {
      _position = p;
      notifyListeners();
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _position = Duration.zero;
      notifyListeners();
    });
  }

  // ✅ Load genres from Jamendo + add Indian genres
  Future<void> loadGenres() async {
    print('🔄 Loading genres (Jamendo + Custom Indian)...');
    _isLoading = true;
    notifyListeners();

    try {
      // 1️⃣ Load Jamendo genres from API
      final jamendoGenres = await _apiService.fetchGenres();
      print('✅ Jamendo returned ${jamendoGenres.length} genres');

      // 2️⃣ Load custom Indian genres
      final customGenres = _getIndianGenres();
      print('🎵 Added ${customGenres.length} custom Indian genres');

      // 3️⃣ Merge them (avoid duplicates by name)
      final seenNames = <String>{};
      _genres = [
        ...jamendoGenres,
        ...customGenres.where((g) {
          final lower = g.name.toLowerCase();
          if (seenNames.contains(lower)) return false;
          seenNames.add(lower);
          return true;
        }),
      ];

      print('✅ Final genre count: ${_genres.length}');
    } catch (e) {
      print('❌ Error loading genres: $e');
      _genres = [..._getDefaultGenres(), ..._getIndianGenres()];
    }

    _isLoading = false;
    notifyListeners();
  }

  // 🇮🇳 Indian and Regional Genres
  List<Genre> _getIndianGenres() {
    final indianGenreNames = [
      'Bollywood', 'Indian', 'Classical Indian', 'Bhangra', 'Devotional',
      'Carnatic', 'Hindustani', 'Sufi', 'Ghazal', 'Qawwali',
      'Tollywood', 'Kollywood', 'Punjabi', 'Tamil', 'Telugu',
      'Malayalam', 'Bengali', 'Marathi'
    ];

    return indianGenreNames.map((name) {
      return Genre.fromJson({
        'id': name,
        'name': name,
      });
    }).toList();
  }

  // 🎧 Fallback genres (if API fails completely)
  List<Genre> _getDefaultGenres() {
    return [
      Genre(
        id: '1',
        name: 'Electronic',
        icon: '🎹',
        colors: [const Color(0xFF8B5CF6), const Color(0xFFEC4899)],
      ),
      Genre(
        id: '2',
        name: 'Rock',
        icon: '🎸',
        colors: [const Color(0xFFEF4444), const Color(0xFFF97316)],
      ),
      Genre(
        id: '3',
        name: 'Jazz',
        icon: '🎺',
        colors: [const Color(0xFF3B82F6), const Color(0xFF06B6D4)],
      ),
      Genre(
        id: '4',
        name: 'Pop',
        icon: '✨',
        colors: [const Color(0xFFEC4899), const Color(0xFFF43F5E)],
      ),
      Genre(
        id: '5',
        name: 'Classical',
        icon: '🎻',
        colors: [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
      ),
      Genre(
        id: '6',
        name: 'Ambient',
        icon: '🌙',
        colors: [const Color(0xFF64748B), const Color(0xFF3B82F6)],
      ),
      Genre(
        id: '7',
        name: 'Folk',
        icon: '🪕',
        colors: [const Color(0xFF10B981), const Color(0xFF059669)],
      ),
      Genre(
        id: '8',
        name: 'Metal',
        icon: '⚡',
        colors: [const Color(0xFFDC2626), const Color(0xFF991B1B)],
      ),
    ];
  }

  // 🎵 Load songs by genre (Jamendo API)
  Future<void> loadSongsByGenre(String genreName) async {
    print('🔄 Loading songs for genre: $genreName');
    _isLoading = true;
    _songs = [];
    notifyListeners();

    try {
      _songs = await _apiService.fetchSongsByGenre(genreName, limit: 50);
      print('✅ Loaded ${_songs.length} songs for "$genreName"');
    } catch (e) {
      print('❌ Error loading songs: $e');
      _songs = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // ▶️ Audio controls
  Future<void> playSong(Song song) async {
    try {
      if (_currentSong?.id == song.id && _isPlaying) {
        await pauseSong();
        return;
      }

      _currentSong = song;
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(song.audioUrl));
      _isPlaying = true;
      print('🎶 Now playing: ${song.name}');
      notifyListeners();
    } catch (e) {
      print('❌ Error playing song: $e');
    }
  }

  Future<void> pauseSong() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> resumeSong() async {
    await _audioPlayer.resume();
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> seekTo(Duration position) async {
    await _audioPlayer.seek(position);
  }

  // ❤️ Favorites
  void toggleFavorite(String songId) {
    if (_favorites.contains(songId)) {
      _favorites.remove(songId);
    } else {
      _favorites.add(songId);
    }
    notifyListeners();
  }

  bool isFavorite(String songId) => _favorites.contains(songId);

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
