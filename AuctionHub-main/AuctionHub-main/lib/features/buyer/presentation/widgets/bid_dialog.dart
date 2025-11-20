import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models/auction_model.dart';

class BidDialog extends StatefulWidget {
  final AuctionModel auction;
  final double minBid;
  final Function(double) onBidPlaced;

  const BidDialog({
    super.key,
    required this.auction,
    required this.minBid,
    required this.onBidPlaced,
  });

  @override
  State<BidDialog> createState() => _BidDialogState();
}

class _BidDialogState extends State<BidDialog> {
  late TextEditingController _bidController;
  double? _bidAmount;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _bidController = TextEditingController(text: widget.minBid.toStringAsFixed(0));
    _bidAmount = widget.minBid;
    _validateBid();
  }

  @override
  void dispose() {
    _bidController.dispose();
    super.dispose();
  }

  void _validateBid() {
    final amount = double.tryParse(_bidController.text);
    setState(() {
      _bidAmount = amount;
      _isValid = amount != null && amount >= widget.minBid;
    });
  }

  void _incrementBid() {
    final current = double.tryParse(_bidController.text) ?? widget.minBid;
    final newAmount = current + widget.auction.bidIncrement;
    _bidController.text = newAmount.toStringAsFixed(0);
    _validateBid();
  }

  void _decrementBid() {
    final current = double.tryParse(_bidController.text) ?? widget.minBid;
    final newAmount = (current - widget.auction.bidIncrement).clamp(widget.minBid, double.infinity);
    _bidController.text = newAmount.toStringAsFixed(0);
    _validateBid();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.gavel,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              'Place Your Bid',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              widget.auction.title,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),

            // Current Bid Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Bid',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '₹${widget.auction.currentBid.toStringAsFixed(0)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Minimum Bid',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '₹${widget.minBid.toStringAsFixed(0)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bid Amount Input
            Row(
              children: [
                IconButton(
                  onPressed: _decrementBid,
                  icon: const Icon(Icons.remove_circle_outline),
                  iconSize: 32,
                  color: theme.colorScheme.primary,
                ),
                Expanded(
                  child: TextField(
                    controller: _bidController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      prefix: const Text('₹ '),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _isValid ? Colors.green : Colors.red,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (value) => _validateBid(),
                  ),
                ),
                IconButton(
                  onPressed: _incrementBid,
                  icon: const Icon(Icons.add_circle_outline),
                  iconSize: 32,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (!_isValid)
              Text(
                'Bid must be at least ₹${widget.minBid.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
            const SizedBox(height: 24),

            // Quick Bid Buttons
            Wrap(
              spacing: 8,
              children: [
                _QuickBidChip(
                  label: '+₹${widget.auction.bidIncrement.toStringAsFixed(0)}',
                  onTap: () {
                    _bidController.text = widget.minBid.toStringAsFixed(0);
                    _validateBid();
                  },
                ),
                _QuickBidChip(
                  label: '+₹${(widget.auction.bidIncrement * 5).toStringAsFixed(0)}',
                  onTap: () {
                    final amount = widget.minBid + (widget.auction.bidIncrement * 4);
                    _bidController.text = amount.toStringAsFixed(0);
                    _validateBid();
                  },
                ),
                _QuickBidChip(
                  label: '+₹${(widget.auction.bidIncrement * 10).toStringAsFixed(0)}',
                  onTap: () {
                    final amount = widget.minBid + (widget.auction.bidIncrement * 9);
                    _bidController.text = amount.toStringAsFixed(0);
                    _validateBid();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isValid
                        ? () {
                            Navigator.pop(context);
                            widget.onBidPlaced(_bidAmount!);
                          }
                        : null,
                    child: const Text('Confirm Bid'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickBidChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickBidChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
    );
  }
}
