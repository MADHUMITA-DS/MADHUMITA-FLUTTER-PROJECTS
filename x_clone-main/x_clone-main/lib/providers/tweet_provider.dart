import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../models/tweet.dart';
import '../models/user.dart' as models;
import '../models/comment.dart';

class TweetProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  
  List<Tweet> _tweets = [];
  final List<Tweet> _bookmarkedTweets = [];
  final Map<String, List<Comment>> _comments = {};
  bool _isLoading = false;

  List<Tweet> get tweets => _tweets;
  List<Tweet> get fwitts => _tweets;
  List<Tweet> get locationTweets => _tweets;
  List<Tweet> get bookmarkedTweets => _bookmarkedTweets;
  bool get isLoading => _isLoading;

  TweetProvider() {
    loadTweets();
  }

  Future<void> loadTweets() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('tweets')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      List<Tweet> loadedTweets = [];

      for (var doc in snapshot.docs) {
        try {
          final data = doc.data();
          
          final authorDoc = await _firestore
              .collection('users')
              .doc(data['authorId'])
              .get();
          
          if (!authorDoc.exists) continue;
          
          final author = models.User.fromJson({
            ...authorDoc.data()!,
            'id': authorDoc.id,
          });

          final tweet = Tweet(
            id: doc.id,
            author: author,
            content: data['content'] ?? '',
            mediaUrls: List<String>.from(data['mediaUrls'] ?? []),
            createdAt: (data['createdAt'] as Timestamp).toDate(),
            likes: data['likes'] ?? 0,
            retweets: data['retweets'] ?? 0,
            replies: data['replies'] ?? 0,
            views: data['views'] ?? 0,
            isLiked: await _checkIfLiked(doc.id),
            isRetweeted: false,
            isBookmarked: await _checkIfBookmarked(doc.id),
          );

          loadedTweets.add(tweet);
        } catch (e) {
          debugPrint('Error loading individual tweet: $e');
        }
      }

      _tweets = loadedTweets;
      
    } catch (e) {
      debugPrint('Error loading tweets: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _checkIfLiked(String tweetId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return false;

    try {
      final likeDoc = await _firestore
          .collection('tweets')
          .doc(tweetId)
          .collection('likes')
          .doc(currentUser.uid)
          .get();

      return likeDoc.exists;
    } catch (e) {
      return false;
    }
  }

  Future<bool> _checkIfBookmarked(String tweetId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return false;

    try {
      final bookmarkDoc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('bookmarks')
          .doc(tweetId)
          .get();

      return bookmarkDoc.exists;
    } catch (e) {
      return false;
    }
  }

  Future<void> addTweet(String content, {List<String>? mediaPaths}) async {
    await addFwitt(content, mediaPaths: mediaPaths);
  }

  Future<void> addFwitt(String content, {List<String>? mediaPaths}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) throw Exception('Not authenticated');

      List<String> mediaUrls = [];

      await _firestore.collection('tweets').add({
        'authorId': currentUser.uid,
        'content': content,
        'mediaUrls': mediaUrls,
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'retweets': 0,
        'replies': 0,
        'views': 0,
      });

      await loadTweets();
    } catch (e) {
      throw Exception('Failed to post tweet: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleLike(String tweetId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return;

    try {
      final tweetRef = _firestore.collection('tweets').doc(tweetId);
      final likeRef = tweetRef.collection('likes').doc(currentUser.uid);
      final likeDoc = await likeRef.get();

      if (likeDoc.exists) {
        await likeRef.delete();
        await tweetRef.update({'likes': FieldValue.increment(-1)});
      } else {
        await likeRef.set({'timestamp': FieldValue.serverTimestamp()});
        await tweetRef.update({'likes': FieldValue.increment(1)});
      }

      await loadTweets();
    } catch (e) {
      debugPrint('Error toggling like: $e');
    }
  }

  Future<void> toggleBookmark(String tweetId) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) return;

    try {
      final bookmarkRef = _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('bookmarks')
          .doc(tweetId);

      final bookmarkDoc = await bookmarkRef.get();

      if (bookmarkDoc.exists) {
        await bookmarkRef.delete();
      } else {
        await bookmarkRef.set({'timestamp': FieldValue.serverTimestamp()});
      }

      await loadTweets();
    } catch (e) {
      debugPrint('Error toggling bookmark: $e');
    }
  }

  Future<void> refreshTweets() async {
    await loadTweets();
  }

  Future<void> refreshFwitts() async {
    await loadTweets();
  }

  Future<void> searchFwitts(String query) async {
    await searchTweets(query);
  }

  Future<void> searchTweets(String query) async {
    _isLoading = true;
    notifyListeners();

    try {
      await loadTweets();
      _tweets = _tweets.where((tweet) {
        return tweet.content.toLowerCase().contains(query.toLowerCase()) ||
            tweet.author.displayName.toLowerCase().contains(query.toLowerCase()) ||
            tweet.author.username.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLocationTweets(String location) async {
    await loadTweets();
  }

  Future<void> refreshLocationTweets(String? location) async {
    await loadTweets();
  }

  void deleteTweet(String tweetId) async {
    try {
      await _firestore.collection('tweets').doc(tweetId).delete();
      await loadTweets();
    } catch (e) {
      debugPrint('Error deleting tweet: $e');
    }
  }

  List<Comment> getCommentsForTweet(String tweetId) {
    return _comments[tweetId] ?? [];
  }

  void addCommentToTweet(String tweetId, Comment comment) {
    if (!_comments.containsKey(tweetId)) {
      _comments[tweetId] = [];
    }
    _comments[tweetId]!.add(comment);
    notifyListeners();
  }
}
