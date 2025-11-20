import 'package:youtube_explode_dart/youtube_explode_dart.dart';

void main() async {
  final yt = YoutubeExplode();

  // Test with a single video
  final url = 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';

  try {
    final video = await yt.videos.get(url);
    print("✅ Video Title: ${video.title}");
  } catch (e) {
    print("❌ Failed to fetch video: $e");
  }

  // Test with a playlist
  try {
    final playlistUrl = 'https://www.youtube.com/playlist?list=PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj';
    final playlistVideos = await yt.playlists.getVideos(playlistUrl).take(5).toList();
    print("✅ Playlist Videos Fetched: ${playlistVideos.length}");
    for (final v in playlistVideos) {
      print(" - ${v.title}");
    }
  } catch (e) {
    print("❌ Failed to fetch playlist: $e");
  }

  yt.close();
}
