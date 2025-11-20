import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final _auth = FirebaseAuth.instance;
    final _dbRef = FirebaseDatabase.instance.ref();
    final user = _auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('No user logged in')));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('My Orders'),
      ),
      body: StreamBuilder(
        stream: _dbRef.child('orders').orderByChild('userId').equalTo(user.uid).onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No orders found.'));
          }

          final event = snapshot.data as DatabaseEvent;
          final data = event.snapshot.value as Map<dynamic, dynamic>?;

          if (data == null) {
            return const Center(child: Text('No orders found.'));
          }

          final orders = data.entries.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (ctx, i) {
              final orderId = orders[i].key;
              final order = orders[i].value as Map<dynamic, dynamic>;

              final status = order['status'] ?? 'pending';
              final total = order['total'] ?? 0.0;
              final items = (order['items'] as List?) ?? [];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order #$orderId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 6),
                      Text('Status: $status'),
                      Text('Total: \$$total'),
                      const SizedBox(height: 6),
                      ...items.map((item) {
                        final map = item as Map<dynamic, dynamic>;
                        return Text("- ${map['title']} x${map['quantity'] ?? 1}");
                      }),
                    ],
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
