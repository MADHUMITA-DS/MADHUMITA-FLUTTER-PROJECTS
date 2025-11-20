import 'package:flutter/material.dart';
import '../../data/models/auction_model.dart';
import '../../../../core/widgets/auction_card.dart';

class AuctionGrid extends StatelessWidget {
  final List<AuctionModel> auctions;
  final VoidCallback? onLoadMore;
  final bool isLoading;

  const AuctionGrid({
    super.key,
    required this.auctions,
    this.onLoadMore,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: auctions.length + (isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == auctions.length) {
          return const Center(child: CircularProgressIndicator());
        }

        return AuctionCard(auction: auctions[index]);
      },
    );
  }
}
