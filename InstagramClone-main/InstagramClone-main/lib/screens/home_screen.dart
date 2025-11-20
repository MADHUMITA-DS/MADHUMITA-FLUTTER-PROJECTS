import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'search_screen.dart';
import 'add_post_screen.dart';
import 'reels_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Mock data for stories
  final List<Map<String, dynamic>> stories = [
    {
      'username': 'Your Story',
      'image':
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      'isLive': false,
      'hasNew': true,
    },
    {
      'username': 'john_doe',
      'image':
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      'isLive': true,
      'hasNew': true,
    },
    {
      'username': 'sarah_s',
      'image':
          'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150',
      'isLive': false,
      'hasNew': true,
    },
    {
      'username': 'mike_t',
      'image':
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      'isLive': false,
      'hasNew': false,
    },
    {
      'username': 'emma_w',
      'image':
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      'isLive': true,
      'hasNew': true,
    },
    {
      'username': 'alex_j',
      'image':
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
      'isLive': false,
      'hasNew': false,
    },
  ];

  // Mock data for posts
  final List<Map<String, dynamic>> posts = [
    {
      'username': 'john_doe',
      'profileImage':
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      'postImage':
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=500',
      'caption': 'Beautiful mountains view! 🏔️ #nature #mountains #travel',
      'likes': 1256,
      'comments': 89,
      'time': '2 hours ago',
      'isLiked': false,
      'isSaved': false,
    },
    {
      'username': 'sarah_s',
      'profileImage':
          'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150',
      'postImage':
          'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=500',
      'caption': 'Sunset vibes 🌅 #sunset #beach #vacation',
      'likes': 892,
      'comments': 45,
      'time': '4 hours ago',
      'isLiked': true,
      'isSaved': false,
    },
    {
      'username': 'mike_t',
      'profileImage':
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      'postImage':
          'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=500',
      'caption': 'Morning workout complete! 💪 #fitness #workout #gym',
      'likes': 2310,
      'comments': 156,
      'time': '6 hours ago',
      'isLiked': false,
      'isSaved': true,
    },
    {
      'username': 'emma_w',
      'profileImage':
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      'postImage':
          'https://images.unsplash.com/photo-1542736667-069246bdbc6d?w=500',
      'caption': 'Coffee and code ☕ #programming #flutter #developer',
      'likes': 567,
      'comments': 23,
      'time': '1 day ago',
      'isLiked': false,
      'isSaved': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _currentIndex == 0
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: const Text(
                'Instagram',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontFamily: 'Instagram',
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.favorite_border, color: Colors.black),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.send_outlined, color: Colors.black),
                ),
              ],
            )
          : null,
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 28),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search, size: 28),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box, size: 28),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library, size: 28),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 28),
            label: '',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeFeed();
      case 1:
        return const SearchScreen();
      case 2:
        return const AddPostScreen();
      case 3:
        return const ReelsScreen();
      case 4:
        return const ProfileScreen();
      default:
        return _buildHomeFeed();
    }
  }

  Widget _buildHomeFeed() {
    return Column(
      children: [
        // Stories Section
        Container(
          height: 110,
          color: Colors.white,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            itemCount: stories.length,
            itemBuilder: (context, index) {
              final story = stories[index];
              return _buildStoryItem(story, index == 0);
            },
          ),
        ),
        const Divider(height: 1, thickness: 0.5),
        // Posts Section
        Expanded(
          child: ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              return _buildPostItem(posts[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStoryItem(Map<String, dynamic> story, bool isYourStory) {
    return Container(
      width: 70,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Story border
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: story['hasNew']
                      ? const LinearGradient(
                          colors: [Colors.pink, Colors.orange],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [Colors.grey.shade400, Colors.grey.shade600],
                        ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage:
                            CachedNetworkImageProvider(story['image']),
                      ),
                    ),
                  ),
                ),
              ),
              // Add button for your story
              if (isYourStory)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: Colors.white, width: 2),
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              // Live badge
              if (story['isLive'] && !isYourStory)
                Positioned(
                  bottom: 2,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            story['username'],
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildPostItem(Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage:
                      CachedNetworkImageProvider(post['profileImage']),
                ),
                const SizedBox(width: 10),
                Text(
                  post['username'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_vert, size: 20),
                ),
              ],
            ),
          ),
          // Post Image
          GestureDetector(
            onDoubleTap: () {
              setState(() {
                post['isLiked'] = true;
                post['likes'] = post['likes'] + 1;
              });
            },
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: post['postImage'],
                  width: double.infinity,
                  height: 400,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey.shade200,
                    height: 400,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey.shade200,
                    height: 400,
                    child: const Icon(Icons.error),
                  ),
                ),
              ],
            ),
          ),
          // Post Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          post['isLiked'] = !post['isLiked'];
                          if (post['isLiked']) {
                            post['likes'] = post['likes'] + 1;
                          } else {
                            post['likes'] = post['likes'] - 1;
                          }
                        });
                      },
                      icon: Icon(
                        post['isLiked']
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: post['isLiked'] ? Colors.red : Colors.black,
                        size: 28,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.chat_bubble_outline, size: 26),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.send, size: 26),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          post['isSaved'] = !post['isSaved'];
                        });
                      },
                      icon: Icon(
                        post['isSaved']
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${post['likes']} likes',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black, fontSize: 14),
                    children: [
                      TextSpan(
                        text: '${post['username']} ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: post['caption']),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'View all ${post['comments']} comments',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  post['time'],
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
