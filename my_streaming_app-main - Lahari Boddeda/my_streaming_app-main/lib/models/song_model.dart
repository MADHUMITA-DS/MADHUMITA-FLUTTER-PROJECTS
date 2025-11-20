class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String imageUrl;
  final String audioUrl;
  final String? videoUrl;
  final Duration duration;
  final String language;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.imageUrl,
    required this.audioUrl,
    required this.videoUrl,
    required this.duration,
    required this.language,
  });
}

class Playlist {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<Song> songs;

  Playlist({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.songs,
  });
}
