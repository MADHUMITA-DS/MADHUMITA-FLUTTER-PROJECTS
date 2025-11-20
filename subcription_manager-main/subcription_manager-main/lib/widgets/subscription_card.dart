import 'package:flutter/material.dart';

class SubscriptionCard extends StatelessWidget {
  final String name;
  final String cost;
  final String nextDate;
  final bool autoRenew;

  const SubscriptionCard({
    Key? key,
    required this.name,
    required this.cost,
    required this.nextDate,
    this.autoRenew = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.subscriptions, color: Colors.white),
        ),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("$cost • Next: $nextDate"),
        trailing: Switch(value: autoRenew, onChanged: (val) {}),
      ),
    );
  }
}
