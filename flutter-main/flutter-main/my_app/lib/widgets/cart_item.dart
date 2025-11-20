import 'package:flutter/material.dart';

class CartItemWidget extends StatelessWidget {
  final String title;
  final double price;
  final int quantity;

  const CartItemWidget({super.key, 
    required this.title,
    required this.price,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('x$quantity'),
            Text('\$${(price * quantity).toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }
}
