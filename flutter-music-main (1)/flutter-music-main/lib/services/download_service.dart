// lib/services/download_service.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';

class DownloadService {
  /// Get app's private download folder
  static Future<String> _getDownloadPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory("${dir.path}/downloads");
    if (!(await downloadDir.exists())) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir.path;
  }

  /// Sanitize file name
  static String _sanitizeFileName(String name) {
    return name.replaceAll(RegExp(r'[<>:"/\\|?*]'), "_").trim();
  }

  /// Download track from backend URL
  static Future<bool> downloadTrack(Track track) async {
    if (track.url == null || track.url!.isEmpty) return false;

    try {
      final response = await http.get(Uri.parse(track.url!));

      if (response.statusCode != 200) return false;

      final dirPath = await _getDownloadPath();
      final safeName = _sanitizeFileName("${track.title} - ${track.artist}");
      final filePath = '$dirPath/$safeName.mp3';

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      await _saveDownloadedFile(filePath);

      debugPrint('✅ Downloaded "${track.title}" → $filePath');
      return true;
    } catch (e) {
      debugPrint('❌ Download failed: $e');
      return false;
    }
  }

  /// Save downloaded file path persistently
  static Future<void> _saveDownloadedFile(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final downloads = prefs.getStringList('downloads') ?? <String>[];
    if (!downloads.contains(filePath)) {
      downloads.add(filePath);
      await prefs.setStringList('downloads', downloads);
    }
  }

  /// Fetch all downloaded files
  static Future<List<String>> getDownloadedFiles() async {
    final prefs = await SharedPreferences.getInstance();
    final paths = prefs.getStringList('downloads') ?? <String>[];

    // Remove missing files
    final existing = <String>[];
    for (final p in paths) {
      if (await File(p).exists()) existing.add(p);
    }
    if (existing.length != paths.length) {
      await prefs.setStringList('downloads', existing);
    }
    return existing;
  }

  /// Delete a downloaded file
  static Future<void> deleteDownloadedFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) await file.delete();

    final prefs = await SharedPreferences.getInstance();
    final downloads = prefs.getStringList('downloads') ?? <String>[];
    downloads.remove(filePath);
    await prefs.setStringList('downloads', downloads);
  }

  /// Show top SnackBar
  static void showTopSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
        backgroundColor: Colors.deepPurple,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
