import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';
import '../widgets/custom_app_bar.dart';
import 'movie_detail_screen.dart';
import '../models/movie.dart';
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final movieService = Provider.of<MovieService>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(title: 'My Watchlist'),
      body: movieService.watchlist.isEmpty
          ? const Center(
              child: Text(
                'No movies in watchlist yet',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.7,
              ),
              itemCount: movieService.watchlist.length,
              itemBuilder: (context, index) {
                final movie = movieService.watchlist[index];
                return MovieCard(
                  movie: movie,
                  width: double.infinity,
                  height: 250,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}