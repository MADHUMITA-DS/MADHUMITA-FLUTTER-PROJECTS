// lib/services/payment_service.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});

class PaymentSuccessResponse {
  final String? paymentId;
  final String? orderId;
  final String? signature;

  PaymentSuccessResponse({this.paymentId, this.orderId, this.signature});
}

class PaymentFailureResponse {
  final int? code;
  final String? message;

  PaymentFailureResponse({this.code, this.message});
}

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onFailure;
  Function()? _onWallet;

  void initialize({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
    required Function() onWallet,
  }) {
    _onSuccess = onSuccess;
    _onFailure = onFailure;
    _onWallet = onWallet;

    debugPrint(kIsWeb
        ? '⚠️ Payment service: Web platform detected - limited functionality'
        : '✅ Payment service: Mobile platform ready');
  }

  Future<void> openCheckout({
    required double amount,
    required String name,
    required String description,
    required String email,
    required String contact,
    required String userId,
    String? auctionId,
  }) async {
    if (kIsWeb) {
      _handleWebPayment(
        amount: amount,
        userId: userId,
        description: description,
      );
      return;
    }

    // Log payment attempt
    await _logPaymentAttempt(
      userId: userId,
      amount: amount,
      description: description,
      auctionId: auctionId,
    );

    debugPrint('💳 Payment details:');
    debugPrint('   Amount: ₹${amount.toStringAsFixed(2)}');
    debugPrint('   User: $name ($email)');

    // Show not implemented message
    if (_onFailure != null) {
      _onFailure!(PaymentFailureResponse(
        code: 1002,
        message: 'Payment gateway integration is being configured. '
            'You can still browse and bid on auctions!',
      ));
    }
  }

  void _handleWebPayment({
    required double amount,
    required String userId,
    required String description,
  }) {
    debugPrint('⚠️ Web payment requested but not available');

    if (_onFailure != null) {
      _onFailure!(PaymentFailureResponse(
        code: 1001,
        message: PaymentService.unavailableMessage,
      ));
    }
  }

  Future<void> _logPaymentAttempt({
    required String userId,
    required double amount,
    required String description,
    String? auctionId,
  }) async {
    try {
      await _firestore.collection('payment_attempts').add({
        'userId': userId,
        'amount': amount,
        'description': description,
        'auctionId': auctionId,
        'timestamp': FieldValue.serverTimestamp(),
        'platform': kIsWeb ? 'web' : 'mobile',
        'status': 'attempted',
      });
    } catch (e) {
      debugPrint('❌ Failed to log payment attempt: $e');
    }
  }

  // Record successful payment in Firestore
  Future<void> recordSuccessfulPayment({
    required String userId,
    required String paymentId,
    required double amount,
    String? auctionId,
  }) async {
    try {
      await _firestore.collection('payments').add({
        'userId': userId,
        'paymentId': paymentId,
        'amount': amount,
        'auctionId': auctionId,
        'status': 'success',
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('✅ Payment recorded: $paymentId');
    } catch (e) {
      debugPrint('❌ Failed to record payment: $e');
    }
  }

  void dispose() {
    _onSuccess = null;
    _onFailure = null;
    _onWallet = null;
    debugPrint('💳 Payment service disposed');
  }

  static bool get isAvailable => !kIsWeb;

  static String get unavailableMessage =>
      'Secure payments are only available on mobile devices.\n'
      'Download the Android or iOS app to complete transactions.';

  static List<String> getAvailablePaymentMethods() {
    return kIsWeb
        ? ['Mobile app required for payments']
        : [
            'Credit/Debit Cards',
            'UPI (Google Pay, PhonePe, etc.)',
            'Net Banking',
            'Mobile Wallets',
            'EMI Options',
          ];
  }
}
