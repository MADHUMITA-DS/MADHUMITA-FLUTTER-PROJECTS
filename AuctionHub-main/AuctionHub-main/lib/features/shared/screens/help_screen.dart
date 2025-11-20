import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HelpCategory(
            title: 'Getting Started',
            items: [
              _HelpItem(
                question: 'How do I create an account?',
                answer:
                    'Tap on "Sign Up" on the login screen and choose your role (Buyer or Seller). Fill in your details and verify your email.',
              ),
              _HelpItem(
                question: 'How do I place a bid?',
                answer:
                    'Browse auctions, select an item, and tap "Place Bid". Enter your bid amount (must be higher than current bid) and confirm.',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _HelpCategory(
            title: 'For Sellers',
            items: [
              _HelpItem(
                question: 'How do I create an auction?',
                answer:
                    'Go to your seller dashboard, tap the "+" button, add photos, fill in details, set pricing, and publish.',
              ),
              _HelpItem(
                question: 'When do I receive payment?',
                answer:
                    'Payment is processed after the auction ends and the buyer completes the transaction. Funds are transferred within 3-5 business days.',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ContactSection(),
        ],
      ),
    );
  }
}

class _HelpCategory extends StatelessWidget {
  final String title;
  final List<_HelpItem> items;

  const _HelpCategory({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...items,
      ],
    );
  }
}

class _HelpItem extends StatelessWidget {
  final String question;
  final String answer;

  const _HelpItem({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(answer),
          ),
        ],
      ),
    );
  }
}

class _ContactSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.support_agent, size: 48),
            const SizedBox(height: 16),
            Text(
              'Still need help?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('Contact our support team'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                // Open email or chat
              },
              icon: const Icon(Icons.email),
              label: const Text('Contact Support'),
            ),
          ],
        ),
      ),
    );
  }
}
