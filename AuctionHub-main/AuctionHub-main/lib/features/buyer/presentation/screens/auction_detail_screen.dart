import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/widgets/countdown_timer.dart';
import '../../../../core/widgets/winner_confetti.dart';
import '../../data/repositories/auction_repository.dart';
import '../../data/repositories/bid_repository.dart';
import '../widgets/bid_dialog.dart';
import '../widgets/image_carousel.dart';
import '../widgets/bid_success_dialog.dart';

class AuctionDetailScreen extends ConsumerStatefulWidget {
  final String auctionId;

  const AuctionDetailScreen({
    super.key,
    required this.auctionId,
  });

  @override
  ConsumerState<AuctionDetailScreen> createState() =>
      _AuctionDetailScreenState();
}

class _AuctionDetailScreenState extends ConsumerState<AuctionDetailScreen> {
  bool _showConfetti = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auctionStream =
        ref.watch(auctionRepositoryProvider).getAuction(widget.auctionId);

    return Scaffold(
      body: StreamBuilder(
        stream: auctionStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Auction not found', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final auction = snapshot.data!;

          return WinnerConfetti(
            show: _showConfetti,
            child: CustomScrollView(
              slivers: [
                // App Bar with Image
                SliverAppBar(
                  expandedHeight: 400,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Image Carousel
                        ImageCarousel(
                          images: auction.images,
                          height: 400,
                        ),

                        // Gradient Overlay
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.7),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () {
                        // Implement share functionality
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () {
                        // Implement favorite toggle
                      },
                    ),
                  ],
                ),

                // Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          auction.title,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Category & Seller
                        Row(
                          children: [
                            Chip(
                              label: Text(auction.category),
                              backgroundColor:
                                  theme.colorScheme.primary.withOpacity(0.1),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.person_outline, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              auction.sellerName,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Countdown Timer
                        if (auction.status == 'active')
                          CountdownTimer(
                            endTime: auction.endTime,
                            onTimerEnd: () {
                              // Refresh auction data
                            },
                          ),
                        const SizedBox(height: 24),

                        // Current Bid Section
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Bid',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '₹${auction.currentBid.toStringAsFixed(0)}',
                                    style:
                                        theme.textTheme.displayMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${auction.bidCount} bids',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        'Min increment: ₹${auction.bidIncrement.toStringAsFixed(0)}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Description
                        Text(
                          'Description',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          auction.description,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),

                        // Specifications
                        if (auction.specifications != null) ...[
                          Text(
                            'Specifications',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...auction.specifications!.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      entry.key,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      entry.value.toString(),
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 24),
                        ],

                        // Bid History
                        Text(
                          'Bid History',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ✅ FIXED Bid History - NO INDEX NEEDED
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('bids')
                              .where('auctionId', isEqualTo: widget.auctionId)
                              .snapshots(), // ✅ NO orderBy!
                          builder: (context, bidSnapshot) {
                            if (bidSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            if (bidSnapshot.hasError) {
                              return Center(
                                child: Text('Error: ${bidSnapshot.error}'),
                              );
                            }

                            if (!bidSnapshot.hasData ||
                                bidSnapshot.data!.docs.isEmpty) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child:
                                      Text('No bids yet. Be the first to bid!'),
                                ),
                              );
                            }

                            // ✅ Convert to map and sort in Dart
                            final allBids = bidSnapshot.data!.docs.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return {
                                'id': doc.id,
                                'bidderName': data['bidderName'] ?? 'Anonymous',
                                'amount': (data['amount'] ?? 0).toDouble(),
                                'timestamp': (data['timestamp'] as Timestamp?)
                                        ?.toDate() ??
                                    DateTime.now(),
                                'isWinning': data['isWinning'] ?? false,
                              };
                            }).toList();

                            // Sort by amount (highest first) in Dart
                            allBids.sort((a, b) => (b['amount'] as double)
                                .compareTo(a['amount'] as double));

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: allBids.length,
                              itemBuilder: (context, index) {
                                final bid = allBids[index];
                                final isWinning = bid['isWinning'] as bool;

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isWinning
                                        ? Colors.green
                                        : Colors.grey.shade300,
                                    child: Icon(
                                      isWinning
                                          ? Icons.emoji_events
                                          : Icons.person,
                                      color: isWinning
                                          ? Colors.white
                                          : Colors.grey,
                                    ),
                                  ),
                                  title: Text(
                                    bid['bidderName'] as String,
                                    style: TextStyle(
                                      fontWeight: isWinning
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  subtitle: Text(
                                    _formatTimestamp(
                                        bid['timestamp'] as DateTime),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${(bid['amount'] as double).toStringAsFixed(0)}',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isWinning ? Colors.green : null,
                                        ),
                                      ),
                                      if (isWinning)
                                        const Text(
                                          'WINNING',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: StreamBuilder(
        stream: auctionStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.status != 'active') {
            return const SizedBox.shrink();
          }

          final auction = snapshot.data!;
          final minBid = auction.currentBid + auction.bidIncrement;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Minimum Bid',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          '₹${minBid.toStringAsFixed(0)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _showBidDialog(auction, minBid),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.gavel),
                        SizedBox(width: 8),
                        Text('Place Bid'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _showBidDialog(auction, double minBid) {
    showDialog(
      context: context,
      builder: (context) => BidDialog(
        auction: auction,
        minBid: minBid,
        onBidPlaced: (amount) {
          _placeBid(auction, amount);
        },
      ),
    );
  }

  Future<void> _placeBid(auction, double amount) async {
    try {
      // Get current user from Firebase Auth
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please login first'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Place the bid
      await ref.read(bidRepositoryProvider).placeBid(
            auctionId: auction.id,
            bidderId: currentUser.uid,
            bidderName: currentUser.displayName ?? 'Anonymous',
            amount: amount,
          );

      // Show confetti effect
      setState(() => _showConfetti = true);

      // Show success animation dialog
      if (mounted) {
        await BidSuccessDialog.show(
          context,
          bidAmount: amount,
          auctionTitle: auction.title,
          useConfetti: false,
        );
      }

      // Hide confetti after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _showConfetti = false);
        }
      });
    } catch (e) {
      debugPrint('Error placing bid: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
