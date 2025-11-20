import 'track.dart';

class Playlist {
  String id;
  String name;
  List<Track> tracks;

  Playlist({
    required this.id,
    required this.name,
    this.tracks = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
        id: json['id'],
        name: json['name'],
        tracks: (json['tracks'] as List<dynamic>?)
                ?.map((t) => Track.fromJson(t))
                .toList() ??
            [],
      );
}
