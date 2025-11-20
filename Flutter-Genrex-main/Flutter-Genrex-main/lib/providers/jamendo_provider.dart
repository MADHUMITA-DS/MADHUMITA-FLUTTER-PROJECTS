import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import '../models/genre.dart';
import '../services/api_service.dart';

class JamendoProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<Genre> _genres = [];
  List<Song> _songs = [];
  List<Song> _searchResults = [];
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isSearching = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Set<String> _favorites = {};
  // ignore: unused_field
  String? _currentGenre;
  int _currentPage = 1;
  bool _hasMoreSongs = true;

  // Getters
  List<Genre> get genres => _genres;
  List<Song> get songs => _songs;
  List<Song> get searchResults => _searchResults;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  Duration get duration => _duration;
  Duration get position => _position;
  Set<String> get favorites => _favorites;
  bool get hasMoreSongs => _hasMoreSongs;

  JamendoProvider() {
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
      playNextSong();
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
      notifyListeners();
    });
  }

  // Load genres from API + custom genres
  Future<void> loadGenres() async {
    print('🔄 Loading genres...');
    _isLoading = true;
    notifyListeners();

    try {
      // Load Jamendo genres from API
      final jamendoGenres = await _apiService.fetchGenres();
      print('✅ Jamendo API returned ${jamendoGenres.length} genres');
      
      // Load custom genres with actual Jamendo tags
      final customGenres = _getWorkingGenres();
      print('🎵 Added ${customGenres.length} custom genres');

      // Merge them (avoid duplicates by name)
      final seenNames = <String>{};
      
      // Add custom genres to seen names first
      for (var genre in customGenres) {
        seenNames.add(genre.name.toLowerCase());
      }

      _genres = [
        ...customGenres, // Put custom genres first
        ...jamendoGenres.where((g) {
          final lower = g.name.toLowerCase();
          if (seenNames.contains(lower)) return false;
          seenNames.add(lower);
          return true;
        }),
      ];

      print('✅ Total loaded: ${_genres.length} genres');
    } catch (e) {
      print('❌ Error loading genres: $e');
      _genres = _getWorkingGenres();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Get genres that actually have songs in Jamendo
  List<Genre> _getWorkingGenres() {
    final workingGenres = [
      // Indian & Asian Music
      {'id': 'indian', 'name': 'Indian'},
      {'id': 'bollywood', 'name': 'Bollywood'},
      {'id': 'asian', 'name': 'Asian'},
      {'id': 'world', 'name': 'World Music'},
      {'id': 'oriental', 'name': 'Oriental'},
      {'id': 'ethnic', 'name': 'Ethnic'},
      
      // Most popular genres with lots of content
      {'id': 'pop', 'name': 'Pop'},
      {'id': 'rock', 'name': 'Rock'},
      {'id': 'electronic', 'name': 'Electronic'},
      {'id': 'jazz', 'name': 'Jazz'},
      {'id': 'classical', 'name': 'Classical'},
      {'id': 'hiphop', 'name': 'Hip Hop'},
      {'id': 'metal', 'name': 'Metal'},
      {'id': 'folk', 'name': 'Folk'},
      {'id': 'blues', 'name': 'Blues'},
      {'id': 'reggae', 'name': 'Reggae'},
      {'id': 'country', 'name': 'Country'},
      {'id': 'ambient', 'name': 'Ambient'},
      {'id': 'punk', 'name': 'Punk'},
      {'id': 'soul', 'name': 'Soul'},
      {'id': 'funk', 'name': 'Funk'},
      {'id': 'indie', 'name': 'Indie'},
      {'id': 'alternative', 'name': 'Alternative'},
      {'id': 'dance', 'name': 'Dance'},
      {'id': 'techno', 'name': 'Techno'},
      {'id': 'house', 'name': 'House'},
      {'id': 'trance', 'name': 'Trance'},
      {'id': 'dubstep', 'name': 'Dubstep'},
      {'id': 'acoustic', 'name': 'Acoustic'},
      {'id': 'lounge', 'name': 'Lounge'},
      {'id': 'chillout', 'name': 'Chillout'},
    ];

    return workingGenres.map((json) => Genre.fromJson(json)).toList();
  }

  // Load songs by genre with pagination
  Future<void> loadSongsByGenre(String genreName, {bool loadMore = false}) async {
    print('🔄 Loading songs for genre: $genreName');
    
    if (loadMore) {
      if (!_hasMoreSongs) {
        print('⚠️ No more songs to load');
        return;
      }
      _currentPage++;
    } else {
      _isLoading = true;
      _songs = [];
      _currentPage = 1;
      _hasMoreSongs = true;
      _currentGenre = genreName;
    }

    notifyListeners();

    try {
      final newSongs = await _apiService.fetchSongsByGenre(
        genreName,
        limit: 50,
        offset: (_currentPage - 1) * 50,
      );

      if (newSongs.isEmpty) {
        _hasMoreSongs = false;
        print('⚠️ No more songs available for "$genreName"');
      } else {
        _songs.addAll(newSongs);
        print('✅ Loaded ${newSongs.length} songs for "$genreName" (Total: ${_songs.length})');
      }
    } catch (e) {
      print('❌ Error loading songs for "$genreName": $e');
      _hasMoreSongs = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Search songs
  Future<void> searchSongs(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      print('🔍 Search cleared');
      notifyListeners();
      return;
    }

    print('🔍 Searching for: "$query"');
    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchSongs(query, limit: 50);
      print('✅ Search found ${_searchResults.length} results for "$query"');
    } catch (e) {
      print('❌ Error searching for "$query": $e');
      _searchResults = [];
    }

    _isSearching = false;
    notifyListeners();
  }

  // Play a song
  Future<void> playSong(Song song, {List<Song>? playlist}) async {
    try {
      // If clicking the same song that's playing, pause it
      if (_currentSong?.id == song.id && _isPlaying) {
        await pauseSong();
        return;
      }

      _currentSong = song;
      
      // Update playlist if provided
      if (playlist != null && playlist.isNotEmpty) {
        _songs = playlist;
      }

      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(song.audioUrl));
      _isPlaying = true;
      
      print('🎶 Now playing: ${song.name} by ${song.artistName}');
      notifyListeners();
    } catch (e) {
      print('❌ Error playing song: $e');
      _isPlaying = false;
      notifyListeners();
    }
  }

  // Pause current song
  Future<void> pauseSong() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    print('⏸️ Paused');
    notifyListeners();
  }

  // Resume current song
  Future<void> resumeSong() async {
    await _audioPlayer.resume();
    _isPlaying = true;
    print('▶️ Resumed');
    notifyListeners();
  }

  // Seek to position
  Future<void> seekTo(Duration position) async {
    await _audioPlayer.seek(position);
    print('⏩ Seeked to ${position.inSeconds}s');
  }

  // Play next song in playlist
  void playNextSong() {
    if (_currentSong == null || _songs.isEmpty) {
      print('⚠️ No playlist or current song');
      return;
    }
    
    final currentIndex = _songs.indexWhere((s) => s.id == _currentSong!.id);
    
    if (currentIndex >= 0 && currentIndex < _songs.length - 1) {
      // Play next song
      playSong(_songs[currentIndex + 1]);
      print('⏭️ Playing next song');
    } else {
      // Loop back to first song
      playSong(_songs[0]);
      print('🔁 Looping to first song');
    }
  }

  // Play previous song in playlist
  void playPreviousSong() {
    if (_currentSong == null || _songs.isEmpty) {
      print('⚠️ No playlist or current song');
      return;
    }
    
    final currentIndex = _songs.indexWhere((s) => s.id == _currentSong!.id);
    
    if (currentIndex > 0) {
      // Play previous song
      playSong(_songs[currentIndex - 1]);
      print('⏮️ Playing previous song');
    } else {
      // Loop to last song
      playSong(_songs[_songs.length - 1]);
      print('🔁 Looping to last song');
    }
  }

  // Toggle favorite
  void toggleFavorite(String songId) {
    if (_favorites.contains(songId)) {
      _favorites.remove(songId);
      print('💔 Removed from favorites');
    } else {
      _favorites.add(songId);
      print('❤️ Added to favorites');
    }
    notifyListeners();
  }

  // Check if song is favorite
  bool isFavorite(String songId) => _favorites.contains(songId);

  // Get all favorite songs
  List<Song> getFavoriteSongs() {
    return _songs.where((song) => _favorites.contains(song.id)).toList();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}