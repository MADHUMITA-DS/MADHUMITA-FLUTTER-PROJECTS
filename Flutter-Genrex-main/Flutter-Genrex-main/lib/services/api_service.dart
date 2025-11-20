import 'dart:convert';
// ignore: unused_import
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/song.dart';
import '../models/genre.dart';

class ApiService {
  static const String baseUrl = 'https://api.jamendo.com/v3.0';
  static const String clientId = '56a00e2f';

  // Fetch genres/tags
  Future<List<Genre>> fetchGenres() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tags/?client_id=$clientId&format=json&limit=50'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Genre.fromJson(json)).toList();
      }
    } catch (e) {
      print('❌ Error fetching genres: $e');
    }
    return [];
  }

  // Fetch songs by genre with improved search
  Future<List<Song>> fetchSongsByGenre(String genreName, {int limit = 50, int offset = 0}) async {
    try {
      // Try multiple search strategies
      List<Song> songs = [];
      
      // Strategy 1: Search by tag
      songs = await _fetchByTag(genreName, limit, offset);
      if (songs.isNotEmpty) return songs;
      
      // Strategy 2: Search by name/query
      songs = await _fetchBySearch(genreName, limit);
      if (songs.isNotEmpty) return songs;
      
      // Strategy 3: Fetch popular songs if specific genre not found
      print('⚠️ No songs found for "$genreName", fetching popular instead');
      return await fetchPopularSongs(limit: limit);
      
    } catch (e) {
      print('❌ Error fetching songs for "$genreName": $e');
      return [];
    }
  }

  // Helper: Fetch by tag
  Future<List<Song>> _fetchByTag(String tag, int limit, int offset) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&tags=$tag&limit=$limit&offset=$offset&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        print('✅ Found ${results.length} songs by tag "$tag"');
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('⚠️ Error fetching by tag: $e');
    }
    return [];
  }

  // Helper: Fetch by search query
  Future<List<Song>> _fetchBySearch(String query, int limit) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&search=$query&limit=$limit&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        print('✅ Found ${results.length} songs by search "$query"');
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('⚠️ Error searching: $e');
    }
    return [];
  }

  // Search songs
  Future<List<Song>> searchSongs(String query, {int limit = 50}) async {
    if (query.isEmpty) return [];
    
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&search=$query&limit=$limit&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        print('🔍 Search "$query" returned ${results.length} results');
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('❌ Error searching songs: $e');
    }
    return [];
  }

  // Fetch popular/trending songs
  Future<List<Song>> fetchPopularSongs({int limit = 50}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&limit=$limit&order=popularity_week&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        print('✅ Fetched ${results.length} popular songs');
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('❌ Error fetching popular songs: $e');
    }
    return [];
  }

  // Fetch new releases
  Future<List<Song>> fetchNewReleases({int limit = 50}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&limit=$limit&order=releasedate_desc&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('❌ Error fetching new releases: $e');
    }
    return [];
  }

  // Fetch songs by multiple tags (for better results)
  Future<List<Song>> fetchByMultipleTags(List<String> tags, {int limit = 50}) async {
    try {
      final tagString = tags.join('+');
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&tags=$tagString&limit=$limit&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('❌ Error fetching by multiple tags: $e');
    }
    return [];
  }

  // Fetch random songs
  Future<List<Song>> fetchRandomSongs({int limit = 50}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/tracks/?client_id=$clientId&format=json&limit=$limit&order=random&include=musicinfo&audioformat=mp32',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Song.fromJson(json)).toList();
      }
    } catch (e) {
      print('❌ Error fetching random songs: $e');
    }
    return [];
  }
}