import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/track_screen.dart';
import '../screens/downloads_screen.dart';
import '../screens/playlist_screen.dart';
import '../screens/profile_screen.dart';
import '../services/audio_service.dart';
import '../models/track.dart';
import 'dart:convert';          // For jsonEncode / jsonDecode
import 'package:http/http.dart' as http;  // For making HTTP requests


class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  const HomeScreen({super.key, required this.name, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  bool loading = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeIn;

  late AnimationController _particlesController;
  final List<_Particle> _particles = List.generate(30, (_) => _Particle.random());

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeIn = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();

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

  @override
  void dispose() {
    _controller.dispose();
    _fadeController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  String _sanitizeUrl(String url) {
    url = url.trim();

    if (url.contains('youtu.be/')) {
      final videoId = url.split('/').last.split('?').first;
      return 'https://www.youtube.com/watch?v=$videoId';
    }

    if (url.contains('youtube.com/watch')) {
      final uri = Uri.parse(url);
      final videoId = uri.queryParameters['v'];
      if (videoId != null) return 'https://www.youtube.com/watch?v=$videoId';
    }

    return url;
  }

  Future<void> _loadTracks() async {
  String url = _controller.text.trim();
  if (url.isEmpty) return;

  url = _sanitizeUrl(url);
  setState(() => loading = true);

  try {
    final audioService = Provider.of<AudioService>(context, listen: false);

    // Fetch track info from backend but DO NOT play
    final response = await http.post(
      Uri.parse('${audioService.backendBase}/get_audio_url'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"url": url}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final track = Track(
        id: url.split("v=").last,
        title: data['title'] ?? 'Unknown',
        url: data['audio_url'],
        artist: 'YouTube',
      );

      // Navigate to TrackScreen with track info
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TrackScreen(tracks: [track])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No tracks found for the given link')),
      );
    }
  } catch (e) {
    debugPrint('Error loading tracks: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load tracks: $e')),
    );
  } finally {
    setState(() => loading = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          SizedBox.expand(
            child: Image.network(
              "https://images.unsplash.com/photo-1507874457470-272b3c8d8ee2?fit=crop&w=1080&q=80",
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.withOpacity(0.4), Colors.blue.withOpacity(0.4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Particle Animation
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ParticlePainter(_particles),
          ),
          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: FadeTransition(
                opacity: _fadeIn,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Row: App Title + Icons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'BlackHole Clone',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(1, 1))],
                          ),
                        ),
                        Row(
                          children: [
                            _BouncingIcon(
                              icon: Icons.download,
                              color: Colors.white,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const DownloadsScreen()),
                                );
                              },
                            ),
                            _BouncingIcon(
                              icon: Icons.playlist_play,
                              color: Colors.white,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const PlaylistScreen()),
                                );
                              },
                            ),
                            _BouncingIcon(
                              icon: Icons.person,
                              color: Colors.white,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProfileScreen(
                                      name: widget.name,
                                      email: widget.email,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 40),
                    // YouTube URL Input
                    TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Enter YouTube link',
                        hintStyle: const TextStyle(color: Colors.white70),
                        prefixIcon: const Icon(Icons.link, color: Colors.white),
                        filled: true,
                        fillColor: Colors.black45,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Load Tracks Button
                    loading
                        ? const Center(child: CircularProgressIndicator(color: Colors.white))
                        : ElevatedButton.icon(
                            onPressed: _loadTracks,
                            icon: const Icon(Icons.search, color: Colors.white),
                            label: const Text('Load Tracks', style: TextStyle(fontSize: 18)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurpleAccent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 12,
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Particle Classes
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

/// Bouncing Icon Widget
class _BouncingIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _BouncingIcon({required this.icon, required this.color, required this.onTap});

  @override
  State<_BouncingIcon> createState() => _BouncingIconState();
}

class _BouncingIconState extends State<_BouncingIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
    _bounce = Tween<double>(begin: 0, end: 10).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _bounce,
        builder: (_, child) => Container(
          margin: EdgeInsets.only(right: 16, bottom: _bounce.value),
          child: Icon(widget.icon, color: widget.color, size: 28),
        ),
      ),
    );
  }
}
