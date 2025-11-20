import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/playlist.dart';
import '../models/track.dart';

class PlaylistService extends ChangeNotifier {
  static const _kStorageKey = 'bh_playlists_v1';

  List<Playlist> _playlists = [];
  List<Playlist> get playlists => List.unmodifiable(_playlists);

  PlaylistService() {
    _loadFromStorage();
  }

  Future<Playlist> createPlaylist(String name) async {
    final playlist = Playlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    _playlists.add(playlist);
    await _saveToStorage();
    notifyListeners();
    return playlist;
  }

  Future<void> renamePlaylist(String playlistId, String newName) async {
    final playlist = _playlists.firstWhere((pl) => pl.id == playlistId);
    playlist.name = newName;
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> deletePlaylist(String playlistId) async {
    _playlists.removeWhere((pl) => pl.id == playlistId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> addTrackToPlaylist(String playlistId, Track track) async {
    final playlist = _playlists.firstWhere((pl) => pl.id == playlistId);
    if (!playlist.tracks.any((t) => t.id == track.id)) {
      playlist.tracks.add(track);
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> removeTrackFromPlaylist(String playlistId, String trackId) async {
    final playlist = _playlists.firstWhere((pl) => pl.id == playlistId);
    playlist.tracks.removeWhere((t) => t.id == trackId);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> moveTrack(String playlistId, int oldIndex, int newIndex) async {
    final playlist = _playlists.firstWhere((pl) => pl.id == playlistId);
    final track = playlist.tracks.removeAt(oldIndex);
    playlist.tracks.insert(newIndex, track);
    await _saveToStorage();
    notifyListeners();
  }

  Playlist getById(String id) =>
      _playlists.firstWhere((pl) => pl.id == id);

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _playlists.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_kStorageKey, jsonList);
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_kStorageKey) ?? [];
    _playlists =
        jsonList.map((s) => Playlist.fromJson(jsonDecode(s))).toList();
    notifyListeners();
  }
}
