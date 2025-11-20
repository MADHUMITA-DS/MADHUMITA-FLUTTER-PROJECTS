class Track {
  final String id;
  final String title;
  final String artist;
  String url; // mutable for storing direct audio URL

  Track({
    required this.id,
    required this.title,
    required this.artist,
    this.url = "",
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'url': url,
      };

  factory Track.fromJson(Map<String, dynamic> json) => Track(
        id: json['id'],
        title: json['title'],
        artist: json['artist'],
        url: json['url'] ?? "",
      );
}
