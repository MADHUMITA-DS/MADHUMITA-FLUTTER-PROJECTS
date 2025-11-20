import 'dart:async'; // Add this import at the top
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/movie_service.dart';
import '../services/auth_service.dart';
import '../widgets/movie_card.dart';
import '../widgets/section_header.dart';
import '../widgets/custom_app_bar.dart';
import 'movie_detail_screen.dart';
import 'profile_screen.dart';
import '../models/movie.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _featuredController = PageController();
  final PageController _highlightsController = PageController();
  int _currentFeaturedIndex = 0;
  int _currentHighlightIndex = 0;
  late Timer _featuredTimer;
  late Timer _highlightsTimer;

  @override
  void initState() {
    super.initState();
    // Start auto-scroll for featured movies
    _startFeaturedAutoScroll();
    // Start auto-scroll for highlights
    _startHighlightsAutoScroll();
  }

  @override
  void dispose() {
    _featuredController.dispose();
    _highlightsController.dispose();
    _featuredTimer.cancel();
    _highlightsTimer.cancel();
    super.dispose();
  }

  void _startFeaturedAutoScroll() {
    _featuredTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_featuredController.hasClients) {
        final movieService = Provider.of<MovieService>(context, listen: false);
        final featuredMovies = _getFeaturedMovies(movieService);
        if (featuredMovies.isNotEmpty) {
          int nextPage = _currentFeaturedIndex + 1;
          if (nextPage >= featuredMovies.length) {
            nextPage = 0;
          }
          _featuredController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  void _startHighlightsAutoScroll() {
    _highlightsTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_highlightsController.hasClients) {
        final movieService = Provider.of<MovieService>(context, listen: false);
        final highlights = _getHighlights(movieService);
        if (highlights.isNotEmpty) {
          int nextPage = _currentHighlightIndex + 1;
          if (nextPage >= highlights.length) {
            nextPage = 0;
          }
          _highlightsController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final movieService = Provider.of<MovieService>(context);
    final authService = Provider.of<AuthService>(context);
    
    final featuredMovies = _getFeaturedMovies(movieService);
    final highlights = _getHighlights(movieService);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(
        title: 'MovieTracker',
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              _showSearchDialog(context, movieService);
            },
          ),
          Consumer<AuthService>(
            builder: (context, authService, child) {
              return PopupMenuButton<String>(
                icon: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.red,
                  child: Text(
                    authService.currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onSelected: (value) {
                  if (value == 'logout') {
                    authService.logout();
                  } else if (value == 'profile') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfileScreen()),
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'profile',
                    child: Row(
                      children: [
                        const Icon(Icons.person, color: Colors.black54),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authService.currentUser?.name ?? 'User',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              authService.currentUser?.email ?? '',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.black54),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Message with User Name
            _buildWelcomeMessage(authService),
            
            // Featured Movies Auto-Scroll Section
            if (featuredMovies.isNotEmpty) ...[
              SectionHeader(
                title: 'Featured Movies',
                onSeeAll: () {
                  _showCategoryMovies(context, 'Featured Movies', featuredMovies);
                },
              ),
              _buildFeaturedCarousel(featuredMovies, context, movieService),
              const SizedBox(height: 8),
              _buildCarouselIndicator(featuredMovies.length, _currentFeaturedIndex),
            ],
            
            // Quick Highlights Auto-Scroll Section
            if (highlights.isNotEmpty) ...[
              SectionHeader(
                title: 'Hot Right Now',
                onSeeAll: () {
                  _showCategoryMovies(context, 'Hot Right Now', highlights);
                },
              ),
              _buildHighlightsCarousel(highlights, context),
              const SizedBox(height: 8),
              _buildCarouselIndicator(highlights.length, _currentHighlightIndex, isSmall: true),
            ],
            
            // Quick Categories Row
            _buildCategoryChips(context, movieService),
            
            // Upcoming Movies Section
            if (movieService.upcomingMovies.isNotEmpty) ...[
              SectionHeader(
                title: 'Coming Soon',
                onSeeAll: () {
                  _showCategoryMovies(context, 'Upcoming Movies', movieService.upcomingMovies);
                },
              ),
              _buildHorizontalMovieList(
                movieService.upcomingMovies.take(10).toList(), 
                context, 
                showReleaseDate: true,
              ),
            ],
            
            // Now Playing Section
            SectionHeader(
              title: 'Now Playing',
              onSeeAll: () {
                _showCategoryMovies(context, 'Now Playing', movieService.currentMovies);
              },
            ),
            _buildHorizontalMovieList(
              movieService.currentMovies.take(10).toList(), 
              context,
            ),
            
            // Top Rated Movies Section
            SectionHeader(
              title: 'Top Rated',
              onSeeAll: () {
                _showCategoryMovies(context, 'Top Rated', _getTopRatedMovies(movieService.movies));
              },
            ),
            _buildHorizontalMovieList(
              _getTopRatedMovies(movieService.movies).take(10).toList(), 
              context,
            ),
            
            // Action Movies Section
            if (movieService.getMoviesByCategory('Action').isNotEmpty) ...[
              SectionHeader(
                title: 'Action Movies',
                onSeeAll: () {
                  _showCategoryMovies(context, 'Action Movies', movieService.getMoviesByCategory('Action'));
                },
              ),
              _buildHorizontalMovieList(
                movieService.getMoviesByCategory('Action').take(10).toList(),
                context,
              ),
            ],
            
            // Sci-Fi Movies Section
            if (movieService.getMoviesByCategory('Sci-Fi').isNotEmpty) ...[
              SectionHeader(
                title: 'Sci-Fi Adventures',
                onSeeAll: () {
                  _showCategoryMovies(context, 'Sci-Fi Movies', movieService.getMoviesByCategory('Sci-Fi'));
                },
              ),
              _buildHorizontalMovieList(
                movieService.getMoviesByCategory('Sci-Fi').take(10).toList(),
                context,
              ),
            ],
            
            // More sections remain the same...
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  List<Movie> _getFeaturedMovies(MovieService movieService) {
    // Get top 5 upcoming or highest rated movies for featured section
    final featured = movieService.upcomingMovies.isNotEmpty 
        ? movieService.upcomingMovies.take(5).toList()
        : _getTopRatedMovies(movieService.movies).take(5).toList();
    
    return featured.isEmpty ? movieService.movies.take(5).toList() : featured;
  }

  List<Movie> _getHighlights(MovieService movieService) {
    // Get recent high-rated movies for highlights
    return _getTopRatedMovies(movieService.currentMovies)
        .where((movie) => movie.rating >= 7.5)
        .take(8)
        .toList();
  }

  Widget _buildFeaturedCarousel(List<Movie> movies, BuildContext context, MovieService movieService) {
    return SizedBox(
      height: 400,
      child: PageView.builder(
        controller: _featuredController,
        itemCount: movies.length,
        onPageChanged: (index) {
          setState(() {
            _currentFeaturedIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final movie = movies[index];
          return _buildFeaturedMovie(movie, context, movieService);
        },
      ),
    );
  }

  Widget _buildHighlightsCarousel(List<Movie> movies, BuildContext context) {
    return SizedBox(
      height: 180,
      child: PageView.builder(
        controller: _highlightsController,
        itemCount: movies.length,
        onPageChanged: (index) {
          setState(() {
            _currentHighlightIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final movie = movies[index];
          return _buildHighlightItem(movie, context);
        },
      ),
    );
  }

  Widget _buildHighlightItem(Movie movie, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movie: movie),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(
            image: NetworkImage(movie.backdropUrl),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.3),
              BlendMode.darken,
            ),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black87, Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Movie Poster
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  movie.imageUrl,
                  width: 80,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 120,
                    color: Colors.grey[800],
                    child: const Icon(Icons.movie, color: Colors.white54),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Movie Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${movie.rating}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${movie.releaseYear}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: movie.genres.take(2).map((genre) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          genre,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
              
              // Play Button
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MovieDetailScreen(movie: movie),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow, color: Colors.white, size: 30),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselIndicator(int length, int currentIndex, {bool isSmall = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (index) {
        return Container(
          width: isSmall ? 6 : 8,
          height: isSmall ? 6 : 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentIndex == index ? Colors.red : Colors.white.withOpacity(0.5),
          ),
        );
      }),
    );
  }

  Widget _buildWelcomeMessage(AuthService authService) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, ${authService.currentUser?.name ?? 'Movie Lover'}!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Discover your next favorite movie',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context, MovieService movieService) {
    final popularGenres = ['Action', 'Sci-Fi', 'Drama', 'Comedy', 'Adventure', 'Thriller'];
    
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: popularGenres.map((genre) {
          final genreMovies = movieService.getMoviesByCategory(genre);
          if (genreMovies.isEmpty) return const SizedBox.shrink();
          
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                genre,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.grey[800],
              selectedColor: Colors.red,
              selected: false,
              onSelected: (selected) {
                _showCategoryMovies(context, '$genre Movies', genreMovies);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeaturedMovie(Movie movie, BuildContext context, MovieService movieService) {
    final isUpcoming = movie.releaseYear > DateTime.now().year;
    final isHighRated = movie.rating >= 8.0;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movie: movie),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Stack(
          children: [
            // Background Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                movie.backdropUrl,
                width: double.infinity,
                height: 400,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey[800],
                    child: const Center(child: CircularProgressIndicator(color: Colors.red)),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[800],
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie, color: Colors.white54, size: 80),
                        SizedBox(height: 16),
                        Text(
                          'Featured Movie',
                          style: TextStyle(color: Colors.white54, fontSize: 18),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
            ),
            
            // Content
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  if (isUpcoming)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'COMING SOON',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isHighRated)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber[700],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'CRITICALLY ACCLAIMED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 12),
                  
                  // Title
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(blurRadius: 10, color: Colors.black87),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Movie Info
                  Row(
                    children: [
                      if (movie.rating > 0) ...[
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${movie.rating}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Text(
                        '${movie.releaseYear}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${movie.duration} min',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Genres
                  Wrap(
                    spacing: 8,
                    children: movie.genres.take(3).map((genre) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        genre,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    )).toList(),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Description Preview
                  Text(
                    movie.description.length > 120 
                        ? '${movie.description.substring(0, 120)}...' 
                        : movie.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      shadows: [
                        Shadow(blurRadius: 5, color: Colors.black87),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MovieDetailScreen(movie: movie),
                              ),
                            );
                          },
                          icon: const Icon(Icons.info_outline, size: 20),
                          label: const Text('Details'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () {
                          movieService.toggleWatchlist(movie.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                movie.isInWatchlist 
                                    ? 'Added to Watchlist' 
                                    : 'Removed from Watchlist',
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        icon: Icon(
                          movie.isInWatchlist ? Icons.bookmark_added : Icons.bookmark_add,
                          color: movie.isInWatchlist ? Colors.blue : Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalMovieList(List<Movie> movies, BuildContext context, {bool showReleaseDate = false}) {
    if (movies.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No movies found',
            style: TextStyle(color: Colors.white54),
          ),
        ),
      );
    }
    
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return MovieCard(
            movie: movie,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MovieDetailScreen(movie: movie),
                ),
              );
            },
            showReleaseDate: showReleaseDate,
          );
        },
      ),
    );
  }

  List<Movie> _getTopRatedMovies(List<Movie> movies) {
    return List.of(movies)
      ..sort((a, b) => b.rating.compareTo(a.rating));
  }

  List<Movie> _getMoviesByGenres(List<Movie> movies, List<String> genres) {
    return movies.where((movie) => 
      movie.genres.any((genre) => genres.contains(genre))
    ).toList();
  }

  void _showCategoryMovies(BuildContext context, String title, List<Movie> movies) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          initialChildSize: 0.7,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return MovieCard(
                        movie: movie,
                        onTap: () {
                          Navigator.pop(context);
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
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSearchDialog(BuildContext context, MovieService movieService) {
    showDialog(
      context: context,
      builder: (context) {
        final searchController = TextEditingController();
        return StatefulBuilder(
          builder: (context, setState) {
            List<Movie> searchResults = [];
            
            void performSearch(String query) {
              if (query.isEmpty) {
                searchResults = [];
              } else {
                searchResults = movieService.movies.where((movie) =>
                  movie.title.toLowerCase().contains(query.toLowerCase()) ||
                  movie.description.toLowerCase().contains(query.toLowerCase()) ||
                  movie.genres.any((genre) => genre.toLowerCase().contains(query.toLowerCase()))
                ).toList();
              }
              setState(() {});
            }
            
            return Dialog(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search movies...',
                              hintStyle: const TextStyle(color: Colors.white54),
                              prefixIcon: const Icon(Icons.search, color: Colors.white54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: performSearch,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  if (searchResults.isNotEmpty)
                    Container(
                      height: 300,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ListView.builder(
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final movie = searchResults[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                movie.imageUrl,
                                width: 40,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 40,
                                      height: 60,
                                      color: Colors.grey[800],
                                      child: const Icon(Icons.movie, color: Colors.white54),
                                    ),
                              ),
                            ),
                            title: Text(
                              movie.title,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              '${movie.releaseYear} • ${movie.genres.take(2).join(', ')}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            trailing: const Icon(Icons.chevron_right, color: Colors.white54),
                            onTap: () {
                              Navigator.pop(context);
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
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}