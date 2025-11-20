import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/track.dart';

class SpotifyService {
  final String token;
  SpotifyService(this.token);

  final baseUrl = 'https://api.spotify.com/v1';

  /// ================================
  /// Get a single track
  /// ================================
  Future<Track> getTrack(String trackId) async {
    final url = Uri.parse('$baseUrl/tracks/$trackId?market=IN');
    final response = await http.get(url, headers: _headers());

    print('Track response: ${response.statusCode}');
    if (response.statusCode != 200) {
      throw Exception('Failed to load track: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return Track(
      id: data['id'],
      title: data['name'],
      artist: (data['artists'] as List).map((a) => a['name']).join(', '),
      url: data['external_urls']?['spotify'] ?? '',
    );
  }

  /// ================================
  /// Get tracks from a playlist (with paging)
  /// ================================
  Future<List<Track>> getPlaylistTracks(String playlistId) async {
    List<Track> allTracks = [];
    String? nextUrl =
        '$baseUrl/playlists/$playlistId/tracks?market=IN&limit=100';

    while (nextUrl != null) {
      final url = Uri.parse(nextUrl);
      final response = await http.get(url, headers: _headers());

      print('Playlist response: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception('Failed to load playlist: ${response.body}');
      }

      final data = jsonDecode(response.body);
      if (data['items'] == null) break;

      final tracks = (data['items'] as List).map<Track?>((item) {
        final track = item['track'];
        if (track == null) return null;
        return Track(
          id: track['id'],
          title: track['name'],
          artist:
              (track['artists'] as List).map((a) => a['name']).join(', '),
          url: track['external_urls']?['spotify'] ?? '',
        );
      }).whereType<Track>().toList();

      allTracks.addAll(tracks);
      nextUrl = data['next'];
    }

    if (allTracks.isEmpty) throw Exception('No tracks found in playlist');
    return allTracks;
  }

  /// ================================
  /// Get tracks from an album (with paging)
  /// ================================
  Future<List<Track>> getAlbumTracks(String albumId) async {
    List<Track> allTracks = [];
    String? nextUrl = '$baseUrl/albums/$albumId/tracks?limit=50&market=IN';

    while (nextUrl != null) {
      final url = Uri.parse(nextUrl);
      final response = await http.get(url, headers: _headers());

      print('Album response: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception('Failed to load album: ${response.body}');
      }

      final data = jsonDecode(response.body);
      if (data['items'] == null) break;

      final tracks = (data['items'] as List).map<Track>((track) {
        return Track(
          id: track['id'],
          title: track['name'],
          artist:
              (track['artists'] as List).map((a) => a['name']).join(', '),
          url: track['external_urls']?['spotify'] ?? '',
        );
      }).toList();

      allTracks.addAll(tracks);
      nextUrl = data['next'];
    }

    if (allTracks.isEmpty) throw Exception('No tracks found in album');
    return allTracks;
  }

  /// ================================
  /// Detect from Spotify URL
  /// ================================
  Future<dynamic> getFromUrl(String url) async {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;

    if (segments.isEmpty) {
      throw Exception('Invalid Spotify URL: $url');
    }

    final type = segments.first; // track / playlist / album
    final id = segments.last.split('?').first;

    print('Parsed type: $type, ID: $id');

    switch (type) {
      case 'track':
        return await getTrack(id);
      case 'playlist':
        return await getPlaylistTracks(id);
      case 'album':
        return await getAlbumTracks(id);
      default:
        throw Exception('Unsupported Spotify URL: $url');
    }
  }

  /// ================================
  /// Headers
  /// ================================
  Map<String, String> _headers() => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
}
