import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  // Mock data for suggested posts
  final List<Map<String, dynamic>> _suggestedPosts = [
    {
      'id': '1',
      'image':
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
      'likes': 1256,
      'comments': 89,
    },
    {
      'id': '2',
      'image':
          'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400',
      'likes': 892,
      'comments': 45,
    },
    {
      'id': '3',
      'image':
          'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
      'likes': 2310,
      'comments': 156,
    },
    {
      'id': '4',
      'image':
          'https://images.unsplash.com/photo-1542736667-069246bdbc6d?w=400',
      'likes': 567,
      'comments': 23,
    },
    {
      'id': '5',
      'image':
          'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=400',
      'likes': 3456,
      'comments': 234,
    },
    {
      'id': '6',
      'image':
          'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400',
      'likes': 1789,
      'comments': 167,
    },
    {
      'id': '7',
      'image':
          'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=400',
      'likes': 2456,
      'comments': 189,
    },
    {
      'id': '8',
      'image':
          'https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=400',
      'likes': 987,
      'comments': 67,
    },
    {
      'id': '9',
      'image':
          'https://images.unsplash.com/photo-1505765050516-f72dcac9c60e?w=400',
      'likes': 1567,
      'comments': 134,
    },
    {
      'id': '10',
      'image':
          'https://images.unsplash.com/photo-1433086966358-54859d0ed716?w=400',
      'likes': 2789,
      'comments': 201,
    },
    {
      'id': '11',
      'image':
          'https://images.unsplash.com/photo-1476820865390-c52aeebb9891?w=400',
      'likes': 1890,
      'comments': 156,
    },
    {
      'id': '12',
      'image':
          'https://images.unsplash.com/photo-1418065460487-3e41a6c84dc5?w=400',
      'likes': 3123,
      'comments': 278,
    },
  ];

  // Mock data for search suggestions
  final List<Map<String, dynamic>> _searchSuggestions = [
    {
      'username': 'travel_diaries',
      'name': 'Travel Diaries',
      'image':
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=150',
      'isVerified': true,
      'isFollowing': false,
    },
    {
      'username': 'foodie_adventures',
      'name': 'Foodie Adventures',
      'image':
          'https://images.unsplash.com/photo-1565958011703-44f9829ba187?w=150',
      'isVerified': false,
      'isFollowing': true,
    },
    {
      'username': 'fitness_motivation',
      'name': 'Fitness Motivation',
      'image':
          'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=150',
      'isVerified': true,
      'isFollowing': false,
    },
    {
      'username': 'art_lovers',
      'name': 'Art Lovers Community',
      'image':
          'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=150',
      'isVerified': false,
      'isFollowing': false,
    },
    {
      'username': 'nature_photography',
      'name': 'Nature Photography',
      'image':
          'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=150',
      'isVerified': true,
      'isFollowing': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {
      _isSearching = _searchController.text.isNotEmpty;
      _searchQuery = _searchController.text;
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _isSearching = false;
      _searchQuery = '';
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _isSearching
                  ? IconButton(
                      icon:
                          const Icon(Icons.close, size: 20, color: Colors.grey),
                      onPressed: _clearSearch,
                    )
                  : null,
              hintText: 'Search',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
            onSubmitted: (value) {
              // Handle search submission
            },
          ),
        ),
      ),
      body: _isSearching ? _buildSearchResults() : _buildSuggestedGrid(),
    );
  }

  Widget _buildSuggestedGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Categories
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildCategory('IGTV'),
              _buildCategory('Travel'),
              _buildCategory('Architecture'),
              _buildCategory('Decor'),
              _buildCategory('Street Style'),
              _buildCategory('Art'),
              _buildCategory('Beauty'),
              _buildCategory('Food'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Grid of suggested posts
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(1),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemCount: _suggestedPosts.length,
            itemBuilder: (context, index) {
              final post = _suggestedPosts[index];
              return _buildGridItem(post);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategory(String title) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildGridItem(Map<String, dynamic> post) {
    return GestureDetector(
      onTap: () {
        // Handle post tap
      },
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: post['image'],
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey.shade200,
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey.shade200,
              child: const Icon(Icons.error, color: Colors.grey),
            ),
          ),
          // Overlay with likes and comments
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite, color: Colors.white, size: 20),
                  SizedBox(height: 4),
                  Icon(Icons.chat_bubble, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    // Filter suggestions based on search query
    final filteredSuggestions = _searchSuggestions.where((user) {
      return user['username']
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          user['name'].toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (filteredSuggestions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredSuggestions.length,
      itemBuilder: (context, index) {
        final user = filteredSuggestions[index];
        return _buildUserSuggestion(user);
      },
    );
  }

  Widget _buildUserSuggestion(Map<String, dynamic> user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: CachedNetworkImageProvider(user['image']),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user['username'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (user['isVerified'])
                      const Icon(Icons.verified, size: 16, color: Colors.blue),
                  ],
                ),
                Text(
                  user['name'],
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                user['isFollowing'] = !user['isFollowing'];
              });
            },
            style: TextButton.styleFrom(
              backgroundColor:
                  user['isFollowing'] ? Colors.transparent : Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: user['isFollowing'] ? Colors.grey : Colors.transparent,
                ),
              ),
            ),
            child: Text(
              user['isFollowing'] ? 'Following' : 'Follow',
              style: TextStyle(
                color: user['isFollowing'] ? Colors.black : Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
