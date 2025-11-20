import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        "question": "How do I reset my password?",
        "answer":
            "Go to Settings > Account > Reset Password and follow the instructions."
      },
      {
        "question": "How can I contact support?",
        "answer":
            "You can reach out to us via email at support@example.com or through the in-app chat."
      },
      {
        "question": "Why am I not receiving notifications?",
        "answer":
            "Make sure notifications are enabled in your device settings and in the app’s notification preferences."
      },
      {
        "question": "How do I delete my account?",
        "answer":
            "Navigate to Settings > Account > Delete Account. Keep in mind this action is irreversible."
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Help & Support"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Frequently Asked Questions",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...faqs.map((faq) => ExpansionTile(
                title: Text(
                  faq["question"]!,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(faq["answer"]!),
                  )
                ],
              )),
          const SizedBox(height: 20),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text("Contact Support"),
            subtitle: const Text("support@example.com"),
            onTap: () {
              // implement email launch here if needed
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text("Live Chat"),
            subtitle: const Text("Chat with our support team"),
            onTap: () {
              // implement chat navigation here
            },
          ),
        ],
      ),
    );
  }
}
