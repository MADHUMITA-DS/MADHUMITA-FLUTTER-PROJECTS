import 'package:flutter/material.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'question': 'What is AuctionHub?',
        'answer':
            'AuctionHub is a real-time auction platform where buyers can bid on items and sellers can list their products for auction.',
      },
      {
        'question': 'How does bidding work?',
        'answer':
            'Each auction has a starting price and minimum bid increment. You can place bids higher than the current highest bid. The highest bidder when the auction ends wins the item.',
      },
      {
        'question': 'Is there a buyer\'s fee?',
        'answer':
            'There are no fees for buyers to bid on auctions. Sellers pay a small commission on successful sales.',
      },
      {
        'question': 'What payment methods are accepted?',
        'answer':
            'We accept credit/debit cards, UPI, net banking, and digital wallets through our secure payment gateway.',
      },
      {
        'question': 'Can I cancel a bid?',
        'answer':
            'Bids are binding and cannot be canceled once placed. Please bid carefully and only on items you intend to purchase.',
      },
      {
        'question': 'How do I know if I won an auction?',
        'answer':
            'You\'ll receive a notification when you win. You can also check your "My Bids" section for winning auctions.',
      },
      {
        'question': 'What if the seller doesn\'t ship my item?',
        'answer':
            'We have buyer protection. If a seller doesn\'t fulfill the order, contact support and we\'ll process a full refund.',
      },
      {
        'question': 'How long does shipping take?',
        'answer':
            'Shipping times vary by seller. Most items ship within 3-5 business days after payment is confirmed.',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQs'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(
                faq['question']!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(faq['answer']!),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
