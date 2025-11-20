import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:lottie/lottie.dart';
import '../providers/cart_provider.dart';

class FakePaymentService {
  /// Start fake payment
  static Future<void> processPayment(
      BuildContext context, CartProvider cart) async {
    // show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    // fake delay (simulate payment)
    await Future.delayed(const Duration(seconds: 2));

    // Save order in Realtime DB
    await _saveOrder(cart);

    Navigator.of(context).pop(); // close loading

    // show success popup
    _showPaymentSuccess(context);

    // clear cart
    cart.clear();
  }

  /// Save order to Realtime Database
  static Future<void> _saveOrder(CartProvider cart) async {
    final dbRef = FirebaseDatabase.instance.ref('orders');

    final order = {
      'items': cart.items.values.map((item) {
        return {
          'productId': item.product.id,
          'title': item.product.title,
          'price': item.product.price,
          'quantity': item.quantity,
          'imageUrl': item.product.imageUrl,
        };
      }).toList(),
      'total': cart.totalPrice,
      'status': 'pending', // admin will update later
      'createdAt': DateTime.now().toIso8601String(),
    };

    await dbRef.push().set(order);
  }

  /// Success popup
  static void _showPaymentSuccess(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'assets/animations/success.json',
                repeat: false,
                height: 150,
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Successful!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Continue Shopping',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
