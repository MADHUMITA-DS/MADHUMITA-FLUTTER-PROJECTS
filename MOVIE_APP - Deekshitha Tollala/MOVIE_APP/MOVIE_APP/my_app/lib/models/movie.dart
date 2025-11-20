class Movie {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String backdropUrl;
  final double rating;
  final int releaseYear;
  final List<String> genres;
  final int duration;
  final String director;
  final List<String> cast;
  bool isFavorite;
  bool isInWatchlist;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.backdropUrl,
    required this.rating,
    required this.releaseYear,
    required this.genres,
    required this.duration,
    required this.director,
    required this.cast,
    this.isFavorite = false,
    this.isInWatchlist = false,
  });

  Movie copyWith({
    bool? isFavorite,
    bool? isInWatchlist,
  }) {
    return Movie(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      backdropUrl: backdropUrl,
      rating: rating,
      releaseYear: releaseYear,
      genres: genres,
      duration: duration,
      director: director,
      cast: cast,
      isFavorite: isFavorite ?? this.isFavorite,
      isInWatchlist: isInWatchlist ?? this.isInWatchlist,
    );
  }
}