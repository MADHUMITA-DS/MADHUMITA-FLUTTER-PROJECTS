import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../data/movie_data.dart';

class MovieService with ChangeNotifier {
  List<Movie> _movies = MovieData.movies;
  List<Movie> _favorites = [];
  List<Movie> _watchlist = [];

  List<Movie> get movies => _movies;
  List<Movie> get favorites => _favorites;
  List<Movie> get watchlist => _watchlist;
  
  // New getters for different movie categories
  List<Movie> get upcomingMovies => MovieData.upcomingMovies;
  List<Movie> get currentMovies => MovieData.currentMovies;
  List<Movie> get classicMovies => MovieData.classicMovies;

  void toggleFavorite(String movieId) {
    final index = _movies.indexWhere((movie) => movie.id == movieId);
    if (index != -1) {
      _movies[index] = _movies[index].copyWith(
        isFavorite: !_movies[index].isFavorite,
      );
      
      if (_movies[index].isFavorite) {
        _favorites.add(_movies[index]);
      } else {
        _favorites.removeWhere((movie) => movie.id == movieId);
      }
      notifyListeners();
    }
  }

  void toggleWatchlist(String movieId) {
    final index = _movies.indexWhere((movie) => movie.id == movieId);
    if (index != -1) {
      _movies[index] = _movies[index].copyWith(
        isInWatchlist: !_movies[index].isInWatchlist,
      );
      
      if (_movies[index].isInWatchlist) {
        _watchlist.add(_movies[index]);
      } else {
        _watchlist.removeWhere((movie) => movie.id == movieId);
      }
      notifyListeners();
    }
  }

  Movie getMovieById(String id) {
    return _movies.firstWhere((movie) => movie.id == id);
  }

  List<Movie> getMoviesByCategory(String category) {
    return _movies.where((movie) => movie.genres.contains(category)).toList();
  }

  List<String> get allGenres {
    final allGenres = _movies.expand((movie) => movie.genres).toSet();
    return allGenres.toList();
  }
}