import 'package:flutter/material.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final PageController _pageController = PageController();
  final List<Map<String, dynamic>> _reels = [];
  int _currentReelIndex = 0;
  bool _isMuted = true;

  @override
  void initState() {
    super.initState();
    _initializeReels();
  }

  void _initializeReels() {
    _reels.addAll([
      {
        'id': '1',
        'username': 'travel_world',
        'profileImage':
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
        'caption': 'Beautiful nature views around the world 🌍 #travel #nature',
        'likes': '125K',
        'comments': '1.2K',
        'isLiked': false,
        'isFollowing': false,
      },
      {
        'id': '2',
        'username': 'fitness_motivation',
        'profileImage':
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=150',
        'caption': 'Daily workout routine 💪 #fitness #workout #gym',
        'likes': '89K',
        'comments': '856',
        'isLiked': true,
        'isFollowing': true,
      },
      {
        'id': '3',
        'username': 'foodie_adventures',
        'profileImage':
            'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150',
        'caption': 'Delicious food recipes 🍕 #food #cooking #recipes',
        'likes': '156K',
        'comments': '2.3K',
        'isLiked': false,
        'isFollowing': false,
      },
      {
        'id': '4',
        'username': 'art_daily',
        'profileImage':
            'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
        'caption': 'Creating amazing art pieces 🎨 #art #painting #creative',
        'likes': '78K',
        'comments': '654',
        'isLiked': false,
        'isFollowing': false,
      },
      {
        'id': '5',
        'username': 'dance_crew',
        'profileImage':
            'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
        'caption': 'Weekend dance session 💃 #dance #music #fun',
        'likes': '234K',
        'comments': '3.4K',
        'isLiked': true,
        'isFollowing': true,
      },
    ]);
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
  }

  void _toggleLike(int index) {
    setState(() {
      _reels[index]['isLiked'] = !_reels[index]['isLiked'];
    });
  }

  void _toggleFollow(int index) {
    setState(() {
      _reels[index]['isFollowing'] = !_reels[index]['isFollowing'];
    });
  }

  void _showCommentsSheet(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsSheet(reel: _reels[index]),
    );
  }

  void _showShareSheet(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareSheet(reel: _reels[index]),
    );
  }

  void _showMoreOptionsSheet(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => MoreOptionsSheet(reel: _reels[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Reels Content
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: _reels.length,
            onPageChanged: (index) {
              setState(() {
                _currentReelIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final reel = _reels[index];
              return _buildReelItem(reel, index);
            },
          ),

          // Top Bar
          _buildTopBar(),

          // Right Side Actions
          Positioned(
            right: 16,
            bottom: 120,
            child: _buildRightActions(_currentReelIndex),
          ),

          // Bottom User Info
          Positioned(
            left: 16,
            bottom: 120,
            child: _buildUserInfo(_currentReelIndex),
          ),

          // Mute Button - Bottom Left
          Positioned(
            left: 16,
            bottom: 60,
            child: _buildMuteButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildReelItem(Map<String, dynamic> reel, int index) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video/Image Background
        Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Video placeholder
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height * 0.7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: NetworkImage(_getPlaceholderImage(index)),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Play icon overlay
                      if (_isMuted)
                        const Center(
                          child: Icon(
                            Icons.play_arrow,
                            size: 80,
                            color: Colors.white54,
                          ),
                        ),

                      // Mute indicator
                      if (_isMuted)
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.volume_off,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Video progress indicator
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: 2,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _reels.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: (MediaQuery.of(context).size.width * 0.9 - 20) /
                            _reels.length,
                        height: 2,
                        decoration: BoxDecoration(
                          color: index == _currentReelIndex
                              ? Colors.white
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // Gradient overlays
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Reels',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.white),
              onPressed: () {
                // Camera functionality
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightActions(int index) {
    final reel = _reels[index];
    return Column(
      children: [
        _buildActionButton(
          icon: reel['isLiked'] ? Icons.favorite : Icons.favorite_border,
          label: reel['likes'],
          color: reel['isLiked'] ? Colors.red : Colors.white,
          onTap: () => _toggleLike(index),
        ),
        const SizedBox(height: 20),
        _buildActionButton(
          icon: Icons.chat_bubble_outline,
          label: reel['comments'],
          onTap: () => _showCommentsSheet(index),
        ),
        const SizedBox(height: 20),
        _buildActionButton(
          icon: Icons.send,
          label: 'Share',
          onTap: () => _showShareSheet(index),
        ),
        const SizedBox(height: 20),
        _buildActionButton(
          icon: Icons.more_vert,
          label: '',
          onTap: () => _showMoreOptionsSheet(index),
        ),
        const SizedBox(height: 20),
        // Profile image for current reel
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: CircleAvatar(
            backgroundImage: NetworkImage(reel['profileImage']),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: color, size: 32),
          onPressed: onTap,
        ),
        if (label.isNotEmpty)
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildUserInfo(int index) {
    final reel = _reels[index];
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info and follow button
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(reel['profileImage']),
              ),
              const SizedBox(width: 12),
              Text(
                reel['username'],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => _toggleFollow(index),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color:
                        reel['isFollowing'] ? Colors.transparent : Colors.red,
                    border: Border.all(
                      color: reel['isFollowing']
                          ? Colors.white
                          : Colors.transparent,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    reel['isFollowing'] ? 'Following' : 'Follow',
                    style: TextStyle(
                      color: reel['isFollowing'] ? Colors.white : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Caption
          Text(
            reel['caption'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          // Music info
          Row(
            children: [
              const Icon(Icons.music_note, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(
                'Original Audio • ${reel['username']}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMuteButton() {
    return GestureDetector(
      onTap: _toggleMute,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white38),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isMuted ? Icons.volume_off : Icons.volume_up,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              _isMuted ? 'Muted' : 'Sound on',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPlaceholderImage(int index) {
    final images = [
      'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
      'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
      'https://images.unsplash.com/photo-1565958011703-44f9829ba187?w=800',
      'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=800',
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800',
    ];
    return images[index % images.length];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

// Comments Sheet
class CommentsSheet extends StatefulWidget {
  final Map<String, dynamic> reel;

  const CommentsSheet({super.key, required this.reel});

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _commentController = TextEditingController();
  final List<Map<String, dynamic>> _comments = [];

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  void _loadComments() {
    _comments.addAll([
      {
        'username': 'user1',
        'comment': 'Amazing content! 😍',
        'time': '2h ago',
        'likes': 12,
        'isLiked': false,
      },
      {
        'username': 'user2',
        'comment': 'This is so inspiring!',
        'time': '1h ago',
        'likes': 8,
        'isLiked': true,
      },
      {
        'username': 'user3',
        'comment': 'Keep up the great work! 👏',
        'time': '45m ago',
        'likes': 5,
        'isLiked': false,
      },
    ]);
  }

  void _addComment() {
    if (_commentController.text.trim().isNotEmpty) {
      setState(() {
        _comments.insert(0, {
          'username': 'you',
          'comment': _commentController.text,
          'time': 'Just now',
          'likes': 0,
          'isLiked': false,
        });
      });
      _commentController.clear();
    }
  }

  void _toggleLike(int index) {
    setState(() {
      _comments[index]['isLiked'] = !_comments[index]['isLiked'];
      if (_comments[index]['isLiked']) {
        _comments[index]['likes']++;
      } else {
        _comments[index]['likes']--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade800)),
            ),
            child: Row(
              children: [
                const Text(
                  'Comments',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.reel['comments'],
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Comments List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _comments.length,
              itemBuilder: (context, index) {
                final comment = _comments[index];
                return _buildCommentItem(comment, index);
              },
            ),
          ),
          // Comment Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade800)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade800,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: _addComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(Map<String, dynamic> comment, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey.shade800,
            child: Text(
              comment['username'][0].toUpperCase(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment['username'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comment['comment'],
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      comment['time'],
                      style:
                          TextStyle(color: Colors.grey.shade400, fontSize: 12),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () => _toggleLike(index),
                      child: Text(
                        'Like',
                        style: TextStyle(
                          color: comment['isLiked']
                              ? Colors.blue
                              : Colors.grey.shade400,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${comment['likes']} likes',
                      style:
                          TextStyle(color: Colors.grey.shade400, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Share Sheet
class ShareSheet extends StatelessWidget {
  final Map<String, dynamic> reel;

  const ShareSheet({super.key, required this.reel});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> users = [
      {'username': 'sarah_j', 'name': 'Sarah Johnson', 'isCloseFriend': true},
      {'username': 'mike_t', 'name': 'Mike Thompson', 'isCloseFriend': true},
      {'username': 'emma_w', 'name': 'Emma Wilson', 'isCloseFriend': false},
      {'username': 'alex_k', 'name': 'Alex Kim', 'isCloseFriend': true},
      {'username': 'lisa_m', 'name': 'Lisa Miller', 'isCloseFriend': false},
      {'username': 'david_l', 'name': 'David Lee', 'isCloseFriend': false},
      {'username': 'jessica_r', 'name': 'Jessica Brown', 'isCloseFriend': true},
    ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade800)),
            ),
            child: const Row(
              children: [
                Text(
                  'Share',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                Text(
                  'Send to',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const TextField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),
          // Users List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return _buildUserShareItem(user);
              },
            ),
          ),
          // Bottom Options
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade800)),
            ),
            child: Column(
              children: [
                _buildShareOption(Icons.message, 'Send in message'),
                _buildShareOption(Icons.email, 'Share to email'),
                _buildShareOption(Icons.link, 'Copy link'),
                _buildShareOption(Icons.download, 'Save'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserShareItem(Map<String, dynamic> user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey.shade800,
            child: Text(
              user['username'][0].toUpperCase(),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['username'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user['name'],
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
          if (user['isCloseFriend'])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.pink.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.pink),
              ),
              child: const Text(
                'Close Friends',
                style: TextStyle(color: Colors.pink, fontSize: 12),
              ),
            ),
          const SizedBox(width: 12),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareOption(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 16),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

// More Options Sheet
class MoreOptionsSheet extends StatelessWidget {
  final Map<String, dynamic> reel;

  const MoreOptionsSheet({super.key, required this.reel});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            child: const Text(
              'More Options',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildOptionItem(Icons.download, 'Download', () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Downloading reel...'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }),
                _buildOptionItem(Icons.bookmark_border, 'Save', () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reel saved to your collection'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }),
                _buildOptionItem(Icons.volume_off, 'Mute', () {
                  Navigator.pop(context);
                  // Mute functionality
                }),
                _buildOptionItem(Icons.flag, 'Report', () {
                  Navigator.pop(context);
                  _showReportDialog(context);
                }),
                _buildOptionItem(Icons.block, 'Block ${reel['username']}', () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${reel['username']} has been blocked'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }),
                _buildOptionItem(Icons.share, 'Share to...', () {
                  Navigator.pop(context);
                  // Share functionality
                }),
                _buildOptionItem(Icons.link, 'Copy link', () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Link copied to clipboard'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white, size: 24),
      title: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      onTap: onTap,
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text(
          'Report',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Why are you reporting this reel?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Thank you for your report'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
