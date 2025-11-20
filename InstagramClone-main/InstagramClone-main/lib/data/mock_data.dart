import '../models/user.dart';
import '../models/post.dart';
import '../models/story.dart';

class MockData {
  static final currentUser = User(
    id: '1',
    username: 'your_username',
    name: 'Your Name',
    profileImageUrl: 'https://picsum.photos/200',
    bio: 'Flutter Developer | Instagram Clone',
    followers: 1200,
    following: 500,
    posts: 45,
  );

  static final List<User> users = [
    User(
      id: '2',
      username: 'johndoe',
      name: 'John Doe',
      profileImageUrl: 'https://picsum.photos/201',
      bio: 'Photographer & Traveler',
      followers: 2500,
      following: 800,
      posts: 120,
    ),
    User(
      id: '3',
      username: 'sarahsmith',
      name: 'Sarah Smith',
      profileImageUrl: 'https://picsum.photos/202',
      bio: 'Artist & Designer',
      followers: 1800,
      following: 600,
      posts: 89,
    ),
    User(
      id: '4',
      username: 'mikejohnson',
      name: 'Mike Johnson',
      profileImageUrl: 'https://picsum.photos/203',
      bio: 'Fitness Coach',
      followers: 3200,
      following: 450,
      posts: 156,
    ),
  ];

  static final List<Post> posts = [
    Post(
      id: '1',
      userId: '2',
      username: 'johndoe',
      profileImageUrl: 'https://picsum.photos/201',
      imageUrl: 'https://picsum.photos/400',
      caption: 'Beautiful sunset at the beach! 🌅 #sunset #beach #vacation',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 245,
      comments: 34,
      isLiked: false,
    ),
    Post(
      id: '2',
      userId: '3',
      username: 'sarahsmith',
      profileImageUrl: 'https://picsum.photos/202',
      imageUrl: 'https://picsum.photos/401',
      caption: 'Working on my new art project! 🎨 #art #design #creative',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      likes: 189,
      comments: 22,
      isLiked: true,
    ),
    Post(
      id: '3',
      userId: '4',
      username: 'mikejohnson',
      profileImageUrl: 'https://picsum.photos/203',
      imageUrl: 'https://picsum.photos/402',
      caption: 'Morning workout complete! 💪 #fitness #workout #health',
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      likes: 312,
      comments: 45,
      isLiked: false,
    ),
  ];

  static final List<Story> stories = [
    Story(
      id: '1',
      userId: '1',
      username: 'Your Story',
      profileImageUrl: 'https://picsum.photos/200',
      imageUrl: 'https://picsum.photos/300',
      isViewed: false,
    ),
    Story(
      id: '2',
      userId: '2',
      username: 'johndoe',
      profileImageUrl: 'https://picsum.photos/201',
      imageUrl: 'https://picsum.photos/301',
      isViewed: false,
    ),
    Story(
      id: '3',
      userId: '3',
      username: 'sarahsmith',
      profileImageUrl: 'https://picsum.photos/202',
      imageUrl: 'https://picsum.photos/302',
      isViewed: true,
    ),
    Story(
      id: '4',
      userId: '4',
      username: 'mikejohnson',
      profileImageUrl: 'https://picsum.photos/203',
      imageUrl: 'https://picsum.photos/303',
      isViewed: false,
    ),
  ];
}
