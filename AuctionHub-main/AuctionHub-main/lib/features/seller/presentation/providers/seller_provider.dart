import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../buyer/data/models/auction_model.dart';
import '../../data/repositories/seller_repository.dart';

// Seller auctions provider
final sellerAuctionsProvider = StreamProvider.family<List<AuctionModel>, String>(
  (ref, sellerId) {
    return ref.watch(sellerRepositoryProvider).getSellerAuctions(sellerId);
  },
);

// All seller auctions (including ended)
final allSellerAuctionsProvider = StreamProvider.family<List<AuctionModel>, String>(
  (ref, sellerId) {
    return ref.watch(sellerRepositoryProvider).getAllSellerAuctions(sellerId);
  },
);

// Seller stats provider
final sellerStatsProvider = StreamProvider.family<Map<String, dynamic>, String>(
  (ref, sellerId) {
    return ref.watch(sellerRepositoryProvider).getSellerStats(sellerId);
  },
);
