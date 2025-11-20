import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

class NowPlayingScreen extends StatefulWidget {
  final List<String> filePaths;
  final List<String>? youtubeUrls; // Optional: YouTube URLs for thumbnails
  final int startIndex;

  const NowPlayingScreen({
    super.key,
    required this.filePaths,
    this.youtubeUrls,
    required this.startIndex,
  });

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _player;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  late int _currentIndex;
  String? albumArt;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Particles
  late AnimationController _particlesController;
  final List<_Particle> _particles = List.generate(30, (_) => _Particle.random());

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _currentIndex = widget.startIndex;

    _initPlayer(widget.filePaths[_currentIndex]);

    // Animations
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    // Particles
    _particlesController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _particlesController.addListener(() {
      setState(() {
        for (var p in _particles) p.update();
      });
    });

    // Audio streams
    _player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _isPlaying = state.playing);
    });
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) _playNext();
    });
  }

  Future<void> _initPlayer(String filePath) async {
    try {
      await _player.setFilePath(filePath);
      setState(() {
        _duration = _player.duration ?? Duration.zero;
        _position = Duration.zero;

        // First, check if a local album art exists
        albumArt = filePath.replaceAll(".mp3", ".jpg");
        if (!File(albumArt!).existsSync()) albumArt = null;

        // If YouTube URL provided, use thumbnail
        if (albumArt == null &&
            widget.youtubeUrls != null &&
            widget.youtubeUrls!.length > _currentIndex) {
          final url = widget.youtubeUrls![_currentIndex];
          final videoId = _extractYoutubeId(url);
          if (videoId != null) {
            albumArt = "https://img.youtube.com/vi/$videoId/maxresdefault.jpg";
          }
        }
      });
    } catch (e) {
      debugPrint("❌ Error loading file: $e");
    }
  }

  String? _extractYoutubeId(String url) {
    final regExp = RegExp(r"(?:v=|\/)([0-9A-Za-z_-]{11}).*");
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  @override
  void dispose() {
    _player.dispose();
    _animController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  void _playNext() {
    if (_currentIndex < widget.filePaths.length - 1) {
      setState(() => _currentIndex++);
      _initPlayer(widget.filePaths[_currentIndex]);
      _player.play();
    }
  }

  void _playPrevious() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _initPlayer(widget.filePaths[_currentIndex]);
      _player.play();
    }
  }

  String _formatTime(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, "0");
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, "0");
    return "$minutes:$seconds";
  }

  Widget animatedItem(Widget child) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(position: _slideAnim, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fileName = p.basename(widget.filePaths[_currentIndex]);

    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                    "https://images.unsplash.com/photo-1507874457470-272b3c8d8ee2"),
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
          // Particles
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ParticlePainter(_particles),
          ),
          SafeArea(
            child: Column(
              children: [
                // Back arrow
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [Colors.blueAccent, Colors.pinkAccent]),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // Album art
                animatedItem(
                  Container(
                    height: 260,
                    width: 260,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.black45,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 25,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      image: albumArt != null
                          ? (albumArt!.startsWith("http")
                              ? DecorationImage(
                                  image: NetworkImage(albumArt!),
                                  fit: BoxFit.cover)
                              : DecorationImage(
                                  image: FileImage(File(albumArt!)),
                                  fit: BoxFit.cover))
                          : null,
                    ),
                    child: albumArt == null
                        ? const Icon(Icons.music_note,
                            size: 100, color: Colors.white70)
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                // Song title
                animatedItem(
                  Text(
                    fileName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black87,
                          offset: Offset(1, 1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 15),
                // Slider
                animatedItem(
                  Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: Colors.blueAccent,
                          inactiveTrackColor: Colors.white24,
                          thumbColor: Colors.pinkAccent,
                          overlayColor: Colors.pinkAccent.withOpacity(0.2),
                        ),
                        child: Slider(
                          value: _position.inSeconds.toDouble(),
                          max: _duration.inSeconds.toDouble() > 0
                              ? _duration.inSeconds.toDouble()
                              : 1,
                          onChanged: (value) async {
                            final pos = Duration(seconds: value.toInt());
                            await _player.seek(pos);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatTime(_position),
                                style: const TextStyle(color: Colors.white)),
                            Text(_formatTime(_duration),
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                // Controls
                animatedItem(
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _controlButton(Icons.skip_previous, _playPrevious,
                          [Colors.blueAccent, Colors.pinkAccent]),
                      const SizedBox(width: 25),
                      _controlButton(
                          _isPlaying ? Icons.pause_circle : Icons.play_circle,
                          () async {
                            if (_isPlaying) await _player.pause();
                            else await _player.play();
                          },
                          [Colors.pinkAccent, Colors.blueAccent],
                          size: 70),
                      const SizedBox(width: 25),
                      _controlButton(Icons.skip_next, _playNext,
                          [Colors.blueAccent, Colors.pinkAccent]),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlButton(IconData icon, VoidCallback onTap, List<Color> colors,
      {double size = 52}) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: colors),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: IconButton(
        iconSize: size,
        color: Colors.white,
        icon: Icon(icon),
        onPressed: onTap,
      ),
    );
  }
}

/// Particles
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
