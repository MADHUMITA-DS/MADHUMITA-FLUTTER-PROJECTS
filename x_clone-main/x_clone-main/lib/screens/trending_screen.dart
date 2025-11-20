import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tweet_provider.dart';
import '../widgets/tweet_card.dart';

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen> {
  int _selectedCategory = 0;

  final List<String> categories = [
    "For you",
    "Trending",
    "News",
    "Sports",
    "Entertainment",
    "Technology",
  ];

  final List<Map<String, dynamic>> trendingTopics = [
    {
      "category": "Technology · Trending",
      "topic": "Flutter 3.24",
      "tweets": "120K"
    },
    {
      "category": "Sports · Trending",
      "topic": "India vs Pakistan",
      "tweets": "220K"
    },
    {
      "category": "Technology · Trending",
      "topic": "Elon Musk",
      "tweets": "95K"
    },
    {
      "category": "Technology · Trending",
      "topic": "AI Revolution",
      "tweets": "80K"
    },
    {
      "category": "Business · Trending",
      "topic": "Startup Funding",
      "tweets": "50K"
    },
    {
      "category": "Entertainment · Trending",
      "topic": "Bollywood",
      "tweets": "45K"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Search bar at top
          SliverAppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            floating: true,
            pinned: false,
            automaticallyImplyLeading: false,
            title: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: TextStyle(color: Colors.grey.shade600),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    Provider.of<TweetProvider>(context, listen: false)
                        .searchFwitts(value);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SearchResultsScreen(query: value),
                      ),
                    );
                  }
                },
              ),
            ),
          ),

          // Category tabs
          SliverPersistentHeader(
            pinned: true,
            delegate: _CategoryTabDelegate(
              categories: categories,
              selectedIndex: _selectedCategory,
              onCategorySelected: (index) {
                setState(() {
                  _selectedCategory = index;
                });
              },
            ),
          ),

          // Trending topics list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = trendingTopics[index];
                return _buildTrendingItem(context, item, index);
              },
              childCount: trendingTopics.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingItem(
      BuildContext context, Map<String, dynamic> item, int index) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TrendingTopicDetailScreen(
              topic: item["topic"]!,
            ),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["category"],
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    item["topic"],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "${item["tweets"]} posts",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.more_horiz, color: Colors.grey.shade600),
              onPressed: () {
                _showOptionsBottomSheet(context, item["topic"]);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsBottomSheet(BuildContext context, String topic) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.not_interested),
                title: Text("Not interested in this"),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: Icon(Icons.volume_off),
                title: Text("Mute $topic"),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Custom delegate for sticky category tabs
class _CategoryTabDelegate extends SliverPersistentHeaderDelegate {
  final List<String> categories;
  final int selectedIndex;
  final Function(int) onCategorySelected;

  _CategoryTabDelegate({
    required this.categories,
    required this.selectedIndex,
    required this.onCategorySelected,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final isSelected = index == selectedIndex;
                return GestureDetector(
                  onTap: () => onCategorySelected(index),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      categories[index],
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.black : Colors.grey.shade600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(height: 1, thickness: 0.5),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 51;

  @override
  double get minExtent => 51;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

/// Search results screen
class SearchResultsScreen extends StatelessWidget {
  final String query;

  const SearchResultsScreen({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          query,
          style: TextStyle(color: Colors.black87),
        ),
      ),
      body: Consumer<TweetProvider>(
        builder: (context, tweetProvider, _) {
          return RefreshIndicator(
            onRefresh: () async {
              await tweetProvider.searchFwitts(query);
            },
            child: ListView.builder(
              itemCount: tweetProvider.fwitts.length,
              itemBuilder: (context, index) {
                return TweetCard(fwitt: tweetProvider.fwitts[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

/// Trending topic detail screen
class TrendingTopicDetailScreen extends StatelessWidget {
  final String topic;

  const TrendingTopicDetailScreen({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          topic,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<TweetProvider>(
        builder: (context, tweetProvider, _) {
          // Load tweets for this topic
          WidgetsBinding.instance.addPostFrameCallback((_) {
            tweetProvider.searchFwitts(topic);
          });

          return RefreshIndicator(
            onRefresh: () async {
              await tweetProvider.searchFwitts(topic);
            },
            child: tweetProvider.fwitts.isEmpty
                ? Center(
                    child: Text(
                      "No posts yet",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: tweetProvider.fwitts.length,
                    itemBuilder: (context, index) {
                      return TweetCard(fwitt: tweetProvider.fwitts[index]);
                    },
                  ),
          );
        },
      ),
    );
  }
}
