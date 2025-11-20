import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auction_model.dart';

final auctionRepositoryProvider = Provider<AuctionRepository>((ref) {
  return AuctionRepository();
});

class AuctionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all active auctions stream
  Stream<List<AuctionModel>> getActiveAuctions() {
    return _firestore
        .collection('auctions')
        .where('status', isEqualTo: 'active')
        .where('endTime', isGreaterThan: Timestamp.now())
        .orderBy('endTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Get auctions by category - FIXED
  Stream<List<AuctionModel>> getAuctionsByCategory(String category) {
    return _firestore
        .collection('auctions')
        .where('category', isEqualTo: category)
        .where('status', isEqualTo: 'active')
        .where('endTime', isGreaterThan: Timestamp.now())
        .orderBy('endTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Search auctions
  Stream<List<AuctionModel>> searchAuctions(String query) {
    return _firestore
        .collection('auctions')
        .where('status', isEqualTo: 'active')
        .orderBy('title')
        .startAt([query])
        .endAt(['$query\uf8ff'])
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Get single auction stream
  Stream<AuctionModel?> getAuction(String auctionId) {
    return _firestore
        .collection('auctions')
        .doc(auctionId)
        .snapshots()
        .map((doc) => doc.exists ? AuctionModel.fromFirestore(doc) : null);
  }

  // Get auction once
  Future<AuctionModel?> getAuctionOnce(String auctionId) async {
    final doc = await _firestore.collection('auctions').doc(auctionId).get();
    return doc.exists ? AuctionModel.fromFirestore(doc) : null;
  }

  // Get ending soon auctions
  Stream<List<AuctionModel>> getEndingSoonAuctions() {
    final now = DateTime.now();
    final twentyFourHoursLater = now.add(const Duration(hours: 24));

    return _firestore
        .collection('auctions')
        .where('status', isEqualTo: 'active')
        .where('endTime', isGreaterThan: Timestamp.now())
        .where('endTime', isLessThan: Timestamp.fromDate(twentyFourHoursLater))
        .orderBy('endTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Get featured auctions
  Stream<List<AuctionModel>> getFeaturedAuctions() {
    return _firestore
        .collection('auctions')
        .where('status', isEqualTo: 'active')
        .orderBy('bidCount', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Get user's favorite auctions
  Stream<List<AuctionModel>> getFavoriteAuctions(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .asyncMap((snapshot) async {
      final auctionIds = snapshot.docs.map((doc) => doc.id).toList();

      if (auctionIds.isEmpty) return <AuctionModel>[];

      final auctions = await Future.wait(
        auctionIds.map((id) => getAuctionOnce(id)),
      );

      return auctions.whereType<AuctionModel>().toList();
    });
  }

  // Toggle favorite
  Future<void> toggleFavorite(String userId, String auctionId) async {
    final favRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(auctionId);

    final doc = await favRef.get();

    if (doc.exists) {
      await favRef.delete();
    } else {
      await favRef.set({
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  // Check if auction is favorited
  Future<bool> isFavorite(String userId, String auctionId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(auctionId)
        .get();

    return doc.exists;
  }
}
