import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/download_service.dart';
import 'now_playing_screen.dart';
import '../animations/slide_route.dart';
import '../animations/fade_route.dart';
import '../animations/scale_route.dart';
import '../animations/animated_loader.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> with TickerProviderStateMixin {
  List<String> downloadedPaths = [];
  bool isLoading = true;
  String transitionType = 'slide';

  late AnimationController _listAnimController;

  // Particles like HomeScreen
  late AnimationController _particlesController;
  final List<_Particle> _particles = List.generate(30, (_) => _Particle.random());

  @override
  void initState() {
    super.initState();

    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _particlesController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _particlesController.addListener(() {
      setState(() {
        for (var p in _particles) p.update();
      });
    });

    _loadDownloads();
  }

  @override
  void dispose() {
    _listAnimController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  Future<void> _loadDownloads() async {
    setState(() => isLoading = true);
    downloadedPaths = await DownloadService.getDownloadedFiles();
    setState(() {
      isLoading = false;
    });
    _listAnimController.forward();
  }

  Future<void> _deleteDownload(String path) async {
    await DownloadService.deleteDownloadedFile(path);
    await _loadDownloads();
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    final i = (log(bytes.toDouble()) / log(1024)).floor();
    final size = bytes / pow(1024, i);
    return "${size.toStringAsFixed(2)} ${suffixes[i]}";
  }

  LinearGradient _tileGradient(int index) {
    final colors = [
      [Colors.deepPurple, Colors.purpleAccent],
      [Colors.indigo, Colors.lightBlueAccent],
      [Colors.teal, Colors.greenAccent],
      [Colors.orange, Colors.deepOrangeAccent],
      [Colors.pink, Colors.redAccent],
    ];
    return LinearGradient(
      colors: colors[index % colors.length],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  PageRoute _getRoute(Widget page) {
    switch (transitionType) {
      case 'fade':
        return FadeRoute(page: page);
      case 'scale':
        return ScaleRoute(page: page);
      default:
        return SlideRoute(page: page);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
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

          // Floating particles
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ParticlePainter(_particles),
          ),

          // Main UI
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  title: const Text(
                    "Downloads",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                            color: Colors.black54,
                            blurRadius: 6,
                            offset: Offset(1, 1))
                      ],
                    ),
                  ),
                  actions: [
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        setState(() => transitionType = value);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'slide', child: Text('Slide')),
                        PopupMenuItem(value: 'fade', child: Text('Fade')),
                        PopupMenuItem(value: 'scale', child: Text('Scale')),
                      ],
                    )
                  ],
                ),
                Expanded(
                  child: isLoading
                      ? const AnimatedLoader()
                      : downloadedPaths.isEmpty
                          ? const Center(
                              child: Text(
                                "No downloads yet",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white70,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: downloadedPaths.length,
                              itemBuilder: (context, index) {
                                final filePath = downloadedPaths[index];
                                final file = File(filePath);
                                final fileName = file.path.split('/').last;
                                if (!file.existsSync()) return const SizedBox();
                                final fileStat = file.statSync();
                                final size = _formatFileSize(fileStat.size);
                                final modified = fileStat.modified;

                                final intervalStart =
                                    index / downloadedPaths.length;
                                final slideAnimation = Tween<Offset>(
                                  begin: const Offset(1, 0),
                                  end: Offset.zero,
                                ).animate(
                                  CurvedAnimation(
                                    parent: _listAnimController,
                                    curve: Interval(intervalStart, 1.0,
                                        curve: Curves.easeOut),
                                  ),
                                );
                                final fadeAnimation =
                                    Tween<double>(begin: 0, end: 1).animate(
                                  CurvedAnimation(
                                    parent: _listAnimController,
                                    curve: Interval(intervalStart, 1.0,
                                        curve: Curves.easeIn),
                                  ),
                                );

                                return SlideTransition(
                                  position: slideAnimation,
                                  child: FadeTransition(
                                    opacity: fadeAnimation,
                                    child: _DownloadTile(
                                      fileName: fileName,
                                      size: size,
                                      modified: modified,
                                      gradient: _tileGradient(index),
                                      onDelete: () => _deleteDownload(filePath),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          _getRoute(
                                            NowPlayingScreen(
                                              filePaths: downloadedPaths,
                                              startIndex: index,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

/// Download Tile
class _DownloadTile extends StatelessWidget {
  final String fileName;
  final String size;
  final DateTime modified;
  final LinearGradient gradient;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _DownloadTile({
    required this.fileName,
    required this.size,
    required this.modified,
    required this.gradient,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: const Icon(Icons.music_note, size: 36, color: Colors.white),
          title: Text(
            fileName,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            "$size • ${modified.toLocal().toString().split('.')[0]}",
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}

/// Floating particles for DownloadsScreen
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