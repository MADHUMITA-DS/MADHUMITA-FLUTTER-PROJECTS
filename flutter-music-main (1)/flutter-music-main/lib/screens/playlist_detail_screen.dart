import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/playlist.dart';
import '../models/track.dart';
import '../services/audio_service.dart';
import '../services/playlist_service.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;
  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  _PlaylistDetailScreenState createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen>
    with TickerProviderStateMixin {
  int currentIndex = 0;
  bool isPlaying = false;
  bool isLoading = false;

  late AnimationController _particlesController;
  final List<_Particle> _particles = List.generate(30, (_) => _Particle.random());

  @override
  void initState() {
    super.initState();
    _particlesController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _particlesController.addListener(() {
      setState(() {
        for (var p in _particles) p.update();
      });
    });
  }

  // Play a track
  Future<void> _playTrack(AudioService audioService, Track track) async {
    if (track.url == null) return; // URL must be set
    setState(() => isLoading = true);
    await audioService.loadAndPlayFromYouTube(track.url!);
    setState(() {
      isPlaying = true;
      isLoading = false;
      currentIndex = widget.playlist.tracks.indexOf(track);
    });
  }

  Future<void> _pauseTrack(AudioService audioService) async {
    await audioService.pause();
    setState(() => isPlaying = false);
  }

  Future<void> _playNext(AudioService audioService) async {
    if (currentIndex < widget.playlist.tracks.length - 1) {
      currentIndex++;
      await _playTrack(audioService, widget.playlist.tracks[currentIndex]);
    }
  }

  Future<void> _playPrevious(AudioService audioService) async {
    if (currentIndex > 0) {
      currentIndex--;
      await _playTrack(audioService, widget.playlist.tracks[currentIndex]);
    }
  }

  void _deleteTrack(PlaylistService playlistService, Track track) async {
    await playlistService.removeTrackFromPlaylist(widget.playlist.id, track.id);
    setState(() {
      widget.playlist.tracks.remove(track);
      if (currentIndex >= widget.playlist.tracks.length) {
        currentIndex = widget.playlist.tracks.length - 1;
        isPlaying = false;
      }
    });
  }

  Widget animatedTile(Widget child, int index) {
    return TweenAnimationBuilder(
      tween: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero),
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOut,
      builder: (context, Offset offset, child) {
        return Transform.translate(
          offset: offset * 100,
          child: Opacity(opacity: 1 - offset.dy, child: child),
        );
      },
      child: child,
    );
  }

  @override
  void dispose() {
    _particlesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioService = Provider.of<AudioService>(context);
    final playlistService = Provider.of<PlaylistService>(context, listen: false);

    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  "https://images.unsplash.com/photo-1507874457470-272b3c8d8ee2",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Floating particles
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ParticlePainter(_particles),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top bar with back arrow
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Colors.purpleAccent, Colors.pinkAccent],
                            ),
                            boxShadow: const [
                              BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
                            ],
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(Icons.arrow_back, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.playlist.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Track list
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.playlist.tracks.length,
                    itemBuilder: (context, index) {
                      final track = widget.playlist.tracks[index];
                      bool isCurrent = index == currentIndex && isPlaying;
                      return animatedTile(
                        Card(
                          color: isCurrent ? Colors.purple[700] : Colors.black45,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            title: Text(
                              track.title,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal),
                            ),
                            subtitle: Text(track.artist,
                                style: TextStyle(
                                    color: isCurrent ? Colors.white70 : Colors.white54)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isCurrent)
                                  isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.blueAccent,
                                          ),
                                        )
                                      : const Icon(Icons.equalizer, color: Colors.blueAccent),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _deleteTrack(playlistService, track),
                                ),
                              ],
                            ),
                            onTap: () => _playTrack(audioService, track),
                          ),
                        ),
                        index,
                      );
                    },
                  ),
                ),
                // Playback Controls
                if (widget.playlist.tracks.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _controlButton(Icons.skip_previous, () => _playPrevious(audioService),
                          colors: [Colors.blueAccent, Colors.cyanAccent]),
                      const SizedBox(width: 20),
                      _controlButton(
                        isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                        () {
                          final currentTrack = widget.playlist.tracks[currentIndex];
                          if (isPlaying) {
                            _pauseTrack(audioService);
                          } else {
                            _playTrack(audioService, currentTrack);
                          }
                        },
                        size: 50,
                        colors: [Colors.deepPurple, Colors.pinkAccent],
                      ),
                      const SizedBox(width: 20),
                      _controlButton(Icons.skip_next, () => _playNext(audioService),
                          colors: [Colors.blueAccent, Colors.cyanAccent]),
                    ],
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.black87,
    );
  }

  Widget _controlButton(IconData icon, VoidCallback onTap,
      {double size = 40, List<Color>? colors}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors ?? [Colors.pinkAccent, Colors.deepPurpleAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: IconButton(
        icon: Icon(icon),
        color: Colors.white,
        iconSize: size,
        onPressed: onTap,
      ),
    );
  }
}

/// Particle animation
class _Particle {
  double x, y, radius, speed;
  Color color;

  _Particle(this.x, this.y, this.radius, this.speed, this.color);

  factory _Particle.random() {
    final rand = Random();
    return _Particle(
      rand.nextDouble() * 400,
      rand.nextDouble() * 800,
      2 + rand.nextDouble() * 4,
      0.2 + rand.nextDouble() * 0.5,
      Colors.primaries[rand.nextInt(Colors.primaries.length)].withOpacity(0.4),
    );
  }

  void update() {
    y -= speed;
    if (y < -10) y = 800;
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var p in particles) {
      paint.color = p.color;
      canvas.drawCircle(Offset(p.x, p.y), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
