import 'package:dio/dio.dart';
import '../models/track.dart';

class YouTubeService {
  final Dio _dio = Dio();
  final String backendBase; // Your Flask backend URL

  YouTubeService({required this.backendBase});

  Future<Track?> getAudioTrack(String youtubeUrl) async {
    try {
      final response = await _dio.post(
        '$backendBase/get_audio',
        data: {"url": youtubeUrl},
      );

      if (response.data['success'] == true) {
        final data = response.data;
        return Track(
          id: youtubeUrl,
          title: data['title'],
          artist: data['artist'],
          url: data['audio_url'],
        );
      } else {
        return null;
      }
    } catch (e) {
      print("YouTubeService error: $e");
      return null;
    }
  }
}
