import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/track.dart';
import '../services/audio_service.dart';
import '../services/download_service.dart';
import '../services/playlist_service.dart';

class TrackScreen extends StatefulWidget {
  final List<Track> tracks;
  const TrackScreen({super.key, required this.tracks});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> with TickerProviderStateMixin {
  int currentIndex = 0;
  bool isDownloading = false;

  late AnimationController _downloadController;
  late AnimationController _bubblesController;
  final List<_Bubble> _bubbles = List.generate(20, (_) => _Bubble.random());

  @override
  void initState() {
    super.initState();
    _downloadController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _bubblesController = AnimationController(vsync: this, duration: const Duration(seconds: 25))..repeat();
    _bubblesController.addListener(() {
      setState(() {
        for (var bubble in _bubbles) bubble.update();
      });
    });
  }

  @override
  void dispose() {
    _downloadController.dispose();
    _bubblesController.dispose();
    super.dispose();
  }

  void _showAddToPlaylist(BuildContext ctx, Track track) async {
    final ps = Provider.of<PlaylistService>(ctx, listen: false);
    final playlists = ps.playlists;

    final selectedId = await showModalBottomSheet<String?>(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Theme.of(ctx).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            bottom: MediaQuery.of(bCtx).viewInsets.bottom + 12,
            top: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add to Playlist', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('No playlists yet. Create one below.'),
                ),
              if (playlists.isNotEmpty)
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: playlists.length,
                    itemBuilder: (ctx, index) {
                      final pl = playlists[index];
                      return ListTile(
                        leading: const Icon(Icons.queue_music_rounded),
                        title: Text(pl.name),
                        subtitle: Text('${pl.tracks.length} songs'),
                        onTap: () => Navigator.of(bCtx).pop(pl.id),
                      );
                    },
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text("New Playlist"),
                onTap: () async {
                  Navigator.of(bCtx).pop(null);
                  final ctrl = TextEditingController();
                  final ok = await showDialog<bool>(
                    context: ctx,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('Create Playlist'),
                      content: TextField(
                        controller: ctrl,
                        decoration: const InputDecoration(hintText: 'Enter playlist name'),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(dCtx).pop(false), child: const Text('Cancel')),
                        ElevatedButton(onPressed: () => Navigator.of(dCtx).pop(true), child: const Text('Create')),
                      ],
                    ),
                  );
                  if (ok == true && ctrl.text.trim().isNotEmpty) {
                    final newPl = await ps.createPlaylist(ctrl.text.trim());
                    await ps.addTrackToPlaylist(newPl.id, track);
                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Added to new playlist')));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (selectedId != null) {
      await ps.addTrackToPlaylist(selectedId, track);
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Added to existing playlist')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tracks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tracks')),
        body: const Center(child: Text('No tracks available')),
      );
    }

    final currentTrack = widget.tracks[currentIndex];

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage("https://images.unsplash.com/photo-1507874457470-272b3c8d8ee2"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.5), Colors.black.withOpacity(0.3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Bubbles
          CustomPaint(size: MediaQuery.of(context).size, painter: _BubblePainter(_bubbles)),
          SafeArea(
            child: Column(
              children: [
                // Top Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(colors: [Colors.purpleAccent, Colors.pinkAccent]),
                            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4))],
                          ),
                          child: const Padding(padding: EdgeInsets.all(6.0), child: Icon(Icons.arrow_back, color: Colors.white)),
                        ),
                      ),
                      const Text('Now Playing', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => _showAddToPlaylist(context, currentTrack),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(colors: [Colors.pinkAccent, Colors.deepPurple]),
                            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4))],
                          ),
                          child: const Padding(padding: EdgeInsets.all(6.0), child: Icon(Icons.playlist_add, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
                // Track Info
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                  child: Column(
                    key: ValueKey(currentTrack.id),
                    children: [
                      Text(currentTrack.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(currentTrack.artist, style: const TextStyle(fontSize: 16, color: Colors.white70)),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                // Buttons: Download + Play/Pause
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Download
                    RotationTransition(
                      turns: isDownloading ? _downloadController : const AlwaysStoppedAnimation(0),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(colors: [Colors.pinkAccent, Colors.deepPurpleAccent]),
                          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 4))],
                        ),
                        child: IconButton(
                          icon: Icon(isDownloading ? Icons.downloading : Icons.download_rounded, size: 32, color: Colors.white),
                          onPressed: isDownloading
                              ? null
                              : () async {
                                  setState(() {
                                    isDownloading = true;
                                    _downloadController.repeat();
                                  });
                                  bool success = await DownloadService.downloadTrack(currentTrack);
                                  setState(() {
                                    isDownloading = false;
                                    _downloadController.stop();
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(success ? "Downloaded: ${currentTrack.title}" : "Download failed!")),
                                  );
                                },
                        ),
                      ),
                    ),
                    const SizedBox(width: 50),
                    // Play/Pause Button
                    Consumer<AudioService>(
  builder: (context, audioService, _) {
    final isPlaying = audioService.isPlaying &&
        audioService.currentTrack?.url == currentTrack.url;

    return SizedBox(
      width: 80,
      height: 80,
      child: ElevatedButton(
        onPressed: () async {
          if (isPlaying) {
            await audioService.pause();
          } else if (audioService.currentTrack?.url == currentTrack.url) {
            await audioService.resume();
          } else {
            // Load and play from TrackScreen
            await audioService.loadAndPlayFromYouTube(currentTrack.url!);
          }
        },
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.black45,
          padding: EdgeInsets.zero,
        ),
        child: Icon(
          isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
          size: 70,
          color: Colors.white,
        ),
      ),
    );
  },
),

                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.black87,
    );
  }
}

// Bubble Animation Classes
class _Bubble {
  double x, y, radius, speed;
  Color color;
  _Bubble(this.x, this.y, this.radius, this.speed, this.color);

  factory _Bubble.random() {
    final rand = Random();
    return _Bubble(rand.nextDouble() * 400, rand.nextDouble() * 800, 10 + rand.nextDouble() * 20, 0.5 + rand.nextDouble(),
        Colors.primaries[rand.nextInt(Colors.primaries.length)].withOpacity(0.3));
  }

  void update() {
    y -= speed;
    if (y < -20) y = 800;
  }
}

class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  _BubblePainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var bubble in bubbles) {
      paint.color = bubble.color;
      canvas.drawCircle(Offset(bubble.x, bubble.y), bubble.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
