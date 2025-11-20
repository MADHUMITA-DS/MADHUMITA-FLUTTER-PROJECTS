import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class BidSuccessDialog extends StatelessWidget {
  final double bidAmount;
  final String auctionTitle;
  final bool useConfetti;

  const BidSuccessDialog({
    super.key,
    required this.bidAmount,
    required this.auctionTitle,
    this.useConfetti = false,
  });

  static Future<void> show(
    BuildContext context, {
    required double bidAmount,
    required String auctionTitle,
    bool useConfetti = false,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BidSuccessDialog(
        bidAmount: bidAmount,
        auctionTitle: auctionTitle,
        useConfetti: useConfetti,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success Animation - CORRECT PATH (no 'assets/' prefix)
            Lottie.asset(
              useConfetti
                  ? 'animations/confetti.json'
                  : 'animations/success.json',
              width: 180,
              height: 180,
              repeat: false,
              animate: true,
            ),
            const SizedBox(height: 24),

            // Title
            const Text(
              'Bid Placed Successfully!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Bid details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.green.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    auctionTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Your Bid: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        '₹${bidAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Message
            const Text(
              'Good luck! You\'ll be notified if someone outbids you.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Close button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
