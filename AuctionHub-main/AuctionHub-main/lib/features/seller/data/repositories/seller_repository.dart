import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../buyer/data/models/auction_model.dart';

final sellerRepositoryProvider = Provider<SellerRepository>((ref) {
  return SellerRepository();
});

class SellerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create auction
  Future<String> createAuction({
    required String sellerId,
    required String sellerName,
    required String title,
    required String description,
    required String category,
    required List<String> images,
    required double startingPrice,
    double? reservePrice,
    required double bidIncrement,
    required DateTime startTime,
    required DateTime endTime,
    Map<String, dynamic>? specifications,
  }) async {
    final auctionRef = _firestore.collection('auctions').doc();

    final auction = {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'title': title,
      'description': description,
      'category': category,
      'images': images,
      'startingPrice': startingPrice,
      'currentBid': startingPrice,
      'reservePrice': reservePrice,
      'bidIncrement': bidIncrement,
      'bidCount': 0,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': 'active',
      'specifications': specifications,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await auctionRef.set(auction);
    return auctionRef.id;
  }

  // Update auction
  Future<void> updateAuction(String auctionId, Map<String, dynamic> updates) async {
    await _firestore.collection('auctions').doc(auctionId).update(updates);
  }

  // Delete/Cancel auction
  Future<void> cancelAuction(String auctionId) async {
    await _firestore.collection('auctions').doc(auctionId).update({
      'status': 'cancelled',
    });
  }

  // Get seller's auctions
  Stream<List<AuctionModel>> getSellerAuctions(String sellerId) {
    return _firestore
        .collection('auctions')
        .where('sellerId', isEqualTo: sellerId)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Get all seller's auctions (including ended)
  Stream<List<AuctionModel>> getAllSellerAuctions(String sellerId) {
    return _firestore
        .collection('auctions')
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  // Get seller stats
  Stream<Map<String, dynamic>> getSellerStats(String sellerId) {
    return _firestore
        .collection('auctions')
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snapshot) {
      final auctions = snapshot.docs.map((doc) => AuctionModel.fromFirestore(doc)).toList();

      final activeAuctions = auctions.where((a) => a.status == 'active').length;
      final completedAuctions = auctions.where((a) => a.status == 'sold').length;
      final totalBids = auctions.fold<int>(0, (sum, a) => sum + a.bidCount);
      final totalSales = auctions
          .where((a) => a.status == 'sold')
          .fold<double>(0, (sum, a) => sum + a.currentBid);

      return {
        'activeAuctions': activeAuctions,
        'completedAuctions': completedAuctions,
        'totalBids': totalBids,
        'totalSales': totalSales,
      };
    });
  }
}
