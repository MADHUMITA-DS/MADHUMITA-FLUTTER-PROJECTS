import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/bid_model.dart';
import '../../data/repositories/bid_repository.dart';

// Auction bids provider
final auctionBidsProvider = StreamProvider.family<List<BidModel>, String>(
  (ref, auctionId) {
    return ref.watch(bidRepositoryProvider).getAuctionBids(auctionId);
  },
);

// User bids provider
final userBidsProvider = StreamProvider.family<List<BidModel>, String>(
  (ref, userId) {
    return ref.watch(bidRepositoryProvider).getUserBids(userId);
  },
);

// User winning bids provider
final userWinningBidsProvider = StreamProvider.family<List<BidModel>, String>(
  (ref, userId) {
    return ref.watch(bidRepositoryProvider).getUserWinningBids(userId);
  },
);
