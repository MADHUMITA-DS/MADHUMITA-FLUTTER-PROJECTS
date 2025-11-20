import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/jamendo_provider.dart';
import '../models/genre.dart';
import '../models/song.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JamendoProvider>().loadGenres();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E1B4B),
              Color(0xFF0F172A),
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<JamendoProvider>(
            builder: (context, provider, child) {
              return Column(
                children: [
                  _buildHeader(),
                  const SearchBarWidget(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 600),
                      switchInCurve: Curves.easeIn,
                      switchOutCurve: Curves.easeOut,
                      child: provider.isSearching
                          ? const Center(
                              key: ValueKey('loading'),
                              child: CircularProgressIndicator(
                                color: Color(0xFF8B5CF6),
                              ),
                            )
                          : provider.searchResults.isNotEmpty
                              ? _AnimatedFadeSlide(
                                  key: const ValueKey('songList'),
                                  child: _buildSongList(
                                      provider, provider.searchResults),
                                )
                              : _AnimatedFadeSlide(
                                  key: const ValueKey('genreGrid'),
                                  child: _buildGenreGrid(provider),
                                ),
                    ),
                  ),
                  const MiniPlayer(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.music_note, size: 32, color: Colors.white),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GenreX Music',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Discover your sound',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGenreGrid(JamendoProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
      );
    }

    if (provider.genres.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.music_off, size: 64, color: Colors.white24),
            SizedBox(height: 16),
            Text(
              'No genres available',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: provider.genres.length,
      itemBuilder: (context, index) {
        final Genre genre = provider.genres[index];
        return _GenreCard(genre: genre);
      },
    );
  }

  Widget _buildSongList(JamendoProvider provider, List<Song> songs) {
    if (songs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.white24),
            SizedBox(height: 16),
            Text(
              'No songs found',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final Song song = songs[index];
        return _SongTile(song: song, songs: songs);
      },
    );
  }
}

// Smooth fade-slide animation wrapper
class _AnimatedFadeSlide extends StatelessWidget {
  final Widget child;

  const _AnimatedFadeSlide({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, offset, _) {
        return Transform.translate(
          offset: Offset(0, offset.dy * 30),
          child: AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 600),
            child: child,
          ),
        );
      },
    );
  }
}

class _GenreCard extends StatelessWidget {
  final Genre genre;

  const _GenreCard({required this.genre});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<JamendoProvider>().loadSongsByGenre(genre.name);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SongsScreen(genre: genre),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: genre.colors,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: genre.colors.first.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: 'genreIcon_${genre.id}',
                    child: Text(
                      genre.icon,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        genre.name,
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Explore tracks',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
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
}

class _SongTile extends StatelessWidget {
  final Song song;
  final List<Song> songs;

  const _SongTile({required this.song, required this.songs});

  @override
  Widget build(BuildContext context) {
    return Consumer<JamendoProvider>(
      builder: (context, provider, child) {
        final isCurrentSong = provider.currentSong?.id == song.id;
        final isPlaying = isCurrentSong && provider.isPlaying;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isCurrentSong
                  ? const Color(0xFF8B5CF6)
                  : Colors.white.withOpacity(0.1),
              width: 1.5,
            ),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: AnimatedScale(
              scale: isPlaying ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isPlaying ? Icons.pause_circle : Icons.music_note,
                  color: Colors.white,
                ),
              ),
            ),
            title: Text(
              song.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              song.artistName,
              style: const TextStyle(color: Colors.white54),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  song.duration,
                  style: const TextStyle(color: Colors.white54),
                ),
                IconButton(
                  icon: Icon(
                    provider.isFavorite(song.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: provider.isFavorite(song.id)
                        ? Colors.red
                        : Colors.white54,
                  ),
                  onPressed: () => provider.toggleFavorite(song.id),
                ),
              ],
            ),
            onTap: () => provider.playSong(song, playlist: songs),
          ),
        );
      },
    );
  }
}

// SONGS SCREEN
class SongsScreen extends StatefulWidget {
  final Genre genre;

  const SongsScreen({super.key, required this.genre});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JamendoProvider>().loadSongsByGenre(widget.genre.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.genre.colors.first,
              widget.genre.colors.last,
              const Color(0xFF0F172A)
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Consumer<JamendoProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.songs.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 16),
                            Text(
                              'Loading songs...',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      );
                    }

                    if (provider.songs.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.music_off,
                                  size: 64, color: Colors.white38),
                              const SizedBox(height: 16),
                              const Text(
                                'No songs available',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try another genre or search for specific songs',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.arrow_back),
                                label: const Text('Back to Genres'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withOpacity(0.2),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return _AnimatedFadeSlide(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: provider.songs.length,
                        itemBuilder: (context, index) {
                          final Song song = provider.songs[index];
                          return _SongListItem(song: song);
                        },
                      ),
                    );
                  },
                ),
              ),
              const MiniPlayer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Hero(
            tag: 'genreIcon_${widget.genre.id}',
            child: Text(
              widget.genre.icon,
              style: const TextStyle(fontSize: 40),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.genre.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Playlist',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SongListItem extends StatelessWidget {
  final Song song;

  const _SongListItem({required this.song});

  @override
  Widget build(BuildContext context) {
    return Consumer<JamendoProvider>(
      builder: (context, provider, child) {
        final isCurrentSong = provider.currentSong?.id == song.id;
        final isPlaying = isCurrentSong && provider.isPlaying;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(isCurrentSong ? 0.15 : 0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: AnimatedScale(
              scale: isPlaying ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isPlaying ? Icons.pause_circle : Icons.music_note,
                  color: Colors.white,
                ),
              ),
            ),
            title: Text(
              song.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              song.artistName,
              style: const TextStyle(color: Colors.white70),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  song.duration,
                  style: const TextStyle(color: Colors.white70),
                ),
                IconButton(
                  icon: Icon(
                    provider.isFavorite(song.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: provider.isFavorite(song.id)
                        ? Colors.red
                        : Colors.white54,
                  ),
                  onPressed: () => provider.toggleFavorite(song.id),
                ),
              ],
            ),
            onTap: () => provider.playSong(song, playlist: provider.songs),
          ),
        );
      },
    );
  }
}
