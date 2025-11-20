import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/auction_model.dart';
import '../../data/repositories/auction_repository.dart';

// Active auctions provider
final activeAuctionsProvider = StreamProvider<List<AuctionModel>>((ref) {
  return ref.watch(auctionRepositoryProvider).getActiveAuctions();
});

// Ending soon auctions provider
final endingSoonAuctionsProvider = StreamProvider<List<AuctionModel>>((ref) {
  return ref.watch(auctionRepositoryProvider).getEndingSoonAuctions();
});

// Featured auctions provider
final featuredAuctionsProvider = StreamProvider<List<AuctionModel>>((ref) {
  return ref.watch(auctionRepositoryProvider).getFeaturedAuctions();
});

// Single auction provider
final auctionProvider = StreamProvider.family<AuctionModel?, String>(
  (ref, auctionId) {
    return ref.watch(auctionRepositoryProvider).getAuction(auctionId);
  },
);

// Category auctions provider
final categoryAuctionsProvider = StreamProvider.family<List<AuctionModel>, String>(
  (ref, category) {
    return ref.watch(auctionRepositoryProvider).getAuctionsByCategory(category);
  },
);

// Search auctions provider
final searchAuctionsProvider = StreamProvider.family<List<AuctionModel>, String>(
  (ref, query) {
    return ref.watch(auctionRepositoryProvider).searchAuctions(query);
  },
);

// Favorites provider
final favoritesProvider = StreamProvider.family<List<AuctionModel>, String>(
  (ref, userId) {
    return ref.watch(auctionRepositoryProvider).getFavoriteAuctions(userId);
  },
);
