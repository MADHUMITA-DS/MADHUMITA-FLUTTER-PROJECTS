import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/seller_repository.dart';

class SalesHistoryScreen extends ConsumerWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellerId = 'current_seller_id'; // Replace with actual seller ID
    final auctionsStream = ref
        .watch(sellerRepositoryProvider)
        .getAllSellerAuctions(sellerId);

    return Scaffold(
      appBar: AppBar(title: const Text('Sales History')),
      body: StreamBuilder(
        stream: auctionsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final auctions = snapshot.data ?? [];
          final soldAuctions =
              auctions.where((a) => a.status == 'sold').toList();

          if (soldAuctions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No Sales Yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('Your completed sales will appear here'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: soldAuctions.length,
            itemBuilder: (context, index) {
              final auction = soldAuctions[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    auction.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Sold for: ₹${auction.currentBid.toStringAsFixed(0)}',
                      ),
                      Text('Bids: ${auction.bidCount}'),
                      Text(
                        'Date: ${auction.endTime.toString().substring(0, 10)}',
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.check_circle, color: Colors.green),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
