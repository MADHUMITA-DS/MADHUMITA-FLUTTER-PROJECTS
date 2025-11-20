class Song {
  final String id;
  final String name;
  final String artistName;
  final String audioUrl;
  final String duration;
  final String? albumName;
  final String? imageUrl;

  Song({
    required this.id,
    required this.name,
    required this.artistName,
    required this.audioUrl,
    required this.duration,
    this.albumName,
    this.imageUrl,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    // Extract audio URL - handle both direct audio field and nested audio object
    String audioUrl = '';
    if (json['audio'] is String) {
      audioUrl = json['audio'];
    } else if (json['audio'] is Map) {
      audioUrl = json['audio']['mp32'] ?? json['audio']['ogg'] ?? '';
    }

    // Extract duration
    int durationSeconds = 0;
    if (json['duration'] is int) {
      durationSeconds = json['duration'];
    } else if (json['duration'] is String) {
      durationSeconds = int.tryParse(json['duration']) ?? 0;
    }

    return Song(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? json['title'] ?? 'Unknown Track',
      artistName: json['artist_name'] ?? json['artist'] ?? 'Unknown Artist',
      audioUrl: audioUrl,
      duration: _formatDuration(durationSeconds),
      albumName: json['album_name'] ?? json['album'],
      imageUrl: json['image'] ?? json['album_image'],
    );
  }

  static String _formatDuration(int seconds) {
    if (seconds <= 0) return '0:00';
    
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'artist_name': artistName,
      'audio': audioUrl,
      'duration': duration,
      'album_name': albumName,
      'image': imageUrl,
    };
  }

  @override
  String toString() {
    return 'Song(id: $id, name: $name, artist: $artistName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Song && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}