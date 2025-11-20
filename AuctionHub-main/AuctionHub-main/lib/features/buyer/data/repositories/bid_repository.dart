import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/bid_model.dart';

final bidRepositoryProvider = Provider<BidRepository>((ref) {
  return BidRepository();
});

class BidRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ YOUR RESEND API KEY
  static const String _resendApiKey = 're_SvHZkaX1_Bx5ukgv9rPF2yyBtkE65UmUZ';

  Future<void> placeBid({
    required String auctionId,
    required String bidderId,
    required String bidderName,
    required double amount,
  }) async {
    final batch = _firestore.batch();

    try {
      // ✅ 1. CHECK IF USER ALREADY HAS A BID ON THIS AUCTION
      final existingBids = await _firestore
          .collection('bids')
          .where('auctionId', isEqualTo: auctionId)
          .where('bidderId', isEqualTo: bidderId)
          .get();

      // ✅ 2. DELETE EXISTING BIDS FROM THIS USER (prevent self-outbidding)
      for (var doc in existingBids.docs) {
        batch.delete(doc.reference);
        debugPrint('🗑️ Deleted old bid from user: ${doc.id}');
      }

      // 3. Add the NEW bid
      final bidRef = _firestore.collection('bids').doc();
      batch.set(bidRef, {
        'auctionId': auctionId,
        'bidderId': bidderId,
        'bidderName': bidderName,
        'amount': amount,
        'timestamp': FieldValue.serverTimestamp(),
        'isWinning': true,
      });

      // 4. Get auction data
      final auctionDoc =
          await _firestore.collection('auctions').doc(auctionId).get();

      if (!auctionDoc.exists) {
        throw Exception('Auction not found');
      }

      final auctionData = auctionDoc.data()!;
      final sellerId = auctionData['sellerId'];

      // 5. Update auction
      final auctionRef = _firestore.collection('auctions').doc(auctionId);

      // ✅ Only increment bid count if this is a NEW bid (not replacing old one)
      final bidCountIncrement = existingBids.docs.isEmpty ? 1 : 0;

      batch.update(auctionRef, {
        'currentPrice': amount,
        'currentBid': amount,
        'bidCount': FieldValue.increment(bidCountIncrement),
        'lastBidderId': bidderId,
        'lastBidderName': bidderName,
        'lastBidTime': FieldValue.serverTimestamp(),
      });

      // 6. Mark previous bids as not winning (EXCEPT the ones we just deleted)
      final previousBids = await _firestore
          .collection('bids')
          .where('auctionId', isEqualTo: auctionId)
          .where('isWinning', isEqualTo: true)
          .get();

      for (var doc in previousBids.docs) {
        // Don't try to update bids we're about to delete
        if (!existingBids.docs.any((existingDoc) => existingDoc.id == doc.id)) {
          batch.update(doc.reference, {'isWinning': false});
        }
      }

      // 7. Create notification for seller (only if bidder is not the seller)
      if (bidderId != sellerId) {
        final sellerNotifRef = _firestore.collection('notifications').doc();
        batch.set(sellerNotifRef, {
          'userId': sellerId,
          'type': 'new_bid',
          'title': 'New Bid on ${auctionData['title']}',
          'message':
              '$bidderName placed a bid of ₹${amount.toStringAsFixed(0)}',
          'auctionId': auctionId,
          'auctionTitle': auctionData['title'],
          'bidderName': bidderName,
          'bidAmount': amount,
          'timestamp': FieldValue.serverTimestamp(),
          'read': false,
          'icon': 'gavel',
          'priority': 'high',
        });
      }

      // 8. Get all previous unique bidders (EXCLUDING current bidder and seller)
      final allBidsSnapshot = await _firestore
          .collection('bids')
          .where('auctionId', isEqualTo: auctionId)
          .get();

      final previousBidders = <String>{};
      for (var bidDoc in allBidsSnapshot.docs) {
        final bidData = bidDoc.data();
        final prevBidderId = bidData['bidderId'];

        // ✅ Exclude: current bidder, seller, and bids we're about to delete
        if (prevBidderId != bidderId &&
            prevBidderId != sellerId &&
            !existingBids.docs
                .any((existingDoc) => existingDoc.id == bidDoc.id)) {
          previousBidders.add(prevBidderId);
        }
      }

      // 9. Create outbid notifications for OTHER bidders
      for (var prevBidderId in previousBidders) {
        final notifRef = _firestore.collection('notifications').doc();
        batch.set(notifRef, {
          'userId': prevBidderId,
          'type': 'outbid',
          'title': 'You\'ve been outbid!',
          'message':
              'Someone bid ₹${amount.toStringAsFixed(0)} on ${auctionData['title']}',
          'auctionId': auctionId,
          'auctionTitle': auctionData['title'],
          'newBidAmount': amount,
          'timestamp': FieldValue.serverTimestamp(),
          'read': false,
          'icon': 'notifications_active',
          'priority': 'high',
        });
      }

      // Commit all Firestore changes
      await batch.commit();

      debugPrint('✅ Bid placed successfully with in-app notifications');

      // ✅ 10. SEND EMAIL TO SELLER (via Resend) - only if bidder is not seller
      if (bidderId != sellerId) {
        final sellerDoc =
            await _firestore.collection('users').doc(sellerId).get();

        if (sellerDoc.exists) {
          final sellerData = sellerDoc.data()!;
          final sellerEmail = sellerData['email'];
          final sellerName =
              sellerData['displayName'] ?? sellerData['name'] ?? 'Seller';

          await _sendEmail(
            to: sellerEmail,
            subject: '🎉 New Bid on ${auctionData['title']}',
            html: _buildSellerEmailTemplate(
              sellerName: sellerName,
              auctionTitle: auctionData['title'],
              bidderName: bidderName,
              bidAmount: amount,
              auctionId: auctionId,
            ),
          );

          debugPrint('✅ Email sent to seller: $sellerEmail');
        }
      }

      // ✅ 11. SEND OUTBID EMAILS TO PREVIOUS BIDDERS
      for (var prevBidderId in previousBidders) {
        try {
          final bidderDoc =
              await _firestore.collection('users').doc(prevBidderId).get();

          if (bidderDoc.exists) {
            final bidderData = bidderDoc.data()!;
            final bidderEmail = bidderData['email'];
            final bidderNameStr =
                bidderData['displayName'] ?? bidderData['name'] ?? 'Bidder';

            await _sendEmail(
              to: bidderEmail,
              subject: '⚠️ You\'ve been outbid on ${auctionData['title']}',
              html: _buildOutbidEmailTemplate(
                bidderName: bidderNameStr,
                auctionTitle: auctionData['title'],
                newBidAmount: amount,
                auctionId: auctionId,
              ),
            );

            debugPrint('✅ Outbid email sent to: $bidderEmail');
          }
        } catch (e) {
          debugPrint('⚠️ Error sending email to bidder: $e');
        }
      }
    } catch (e) {
      debugPrint('❌ Error placing bid: $e');
      rethrow;
    }
  }

  // ✅ RESEND API EMAIL SENDER
  Future<void> _sendEmail({
    required String to,
    required String subject,
    required String html,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.resend.com/emails'),
        headers: {
          'Authorization': 'Bearer $_resendApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'from': 'AuctionHub <onboarding@resend.dev>',
          'to': [to],
          'subject': subject,
          'html': html,
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Email sent successfully to $to');
      } else {
        debugPrint('❌ Email failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ Email error: $e');
    }
  }

  // ✅ EMAIL TEMPLATE FOR SELLER
  String _buildSellerEmailTemplate({
    required String sellerName,
    required String auctionTitle,
    required String bidderName,
    required double bidAmount,
    required String auctionId,
  }) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333; max-width: 600px; margin: 0 auto; padding: 20px;">
  <div style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0;">
    <h1 style="margin: 0; font-size: 28px;">🎉 New Bid Alert!</h1>
  </div>
  
  <div style="background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px;">
    <p style="font-size: 16px;">Hi <strong>$sellerName</strong>,</p>
    
    <p style="font-size: 16px;">Great news! <strong>$bidderName</strong> just placed a bid on your auction:</p>
    
    <div style="background: white; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #667eea;">
      <h2 style="color: #333; margin: 0 0 10px 0; font-size: 20px;">$auctionTitle</h2>
      <p style="margin: 10px 0; color: #666;">New Bid Amount:</p>
      <p style="font-size: 36px; color: #667eea; font-weight: bold; margin: 10px 0;">₹${bidAmount.toStringAsFixed(0)}</p>
    </div>
    
    <div style="text-align: center; margin-top: 30px;">
      <a href="http://localhost:58953/#/auction/$auctionId" 
         style="background: #667eea; color: white; padding: 14px 28px; text-decoration: none; border-radius: 5px; display: inline-block; font-weight: bold;">
        View Auction Details
      </a>
    </div>
  </div>
  
  <p style="text-align: center; color: #999; font-size: 12px; margin-top: 20px;">
    © ${DateTime.now().year} AuctionHub. All rights reserved.
  </p>
</body>
</html>
''';
  }

  // ✅ EMAIL TEMPLATE FOR OUTBID NOTIFICATION
  String _buildOutbidEmailTemplate({
    required String bidderName,
    required String auctionTitle,
    required double newBidAmount,
    required String auctionId,
  }) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333; max-width: 600px; margin: 0 auto; padding: 20px;">
  <div style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0;">
    <h1 style="margin: 0; font-size: 28px;">⚠️ You've Been Outbid!</h1>
  </div>
  
  <div style="background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px;">
    <p style="font-size: 16px;">Hi <strong>$bidderName</strong>,</p>
    
    <p style="font-size: 16px;">Someone just placed a higher bid on:</p>
    
    <div style="background: white; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #f5576c;">
      <h2 style="color: #333; margin: 0 0 10px 0; font-size: 20px;">$auctionTitle</h2>
      <p style="margin: 10px 0; color: #666;">New Highest Bid:</p>
      <p style="font-size: 36px; color: #f5576c; font-weight: bold; margin: 10px 0;">₹${newBidAmount.toStringAsFixed(0)}</p>
    </div>
    
    <p style="font-size: 16px;">Don't miss out! Place a higher bid to win this auction.</p>
    
    <div style="text-align: center; margin-top: 30px;">
      <a href="http://localhost:58953/#/auction/$auctionId" 
         style="background: #f5576c; color: white; padding: 14px 28px; text-decoration: none; border-radius: 5px; display: inline-block; font-weight: bold;">
        Place a New Bid
      </a>
    </div>
  </div>
  
  <p style="text-align: center; color: #999; font-size: 12px; margin-top: 20px;">
    © ${DateTime.now().year} AuctionHub. All rights reserved.
  </p>
</body>
</html>
''';
  }

  // ✅ GET AUCTION BIDS - Real-time updates (NO INDEX NEEDED)
  Stream<List<BidModel>> getAuctionBids(String auctionId) {
    return _firestore
        .collection('bids')
        .where('auctionId', isEqualTo: auctionId)
        .snapshots()
        .map((snapshot) {
      final bids =
          snapshot.docs.map((doc) => BidModel.fromFirestore(doc)).toList();
      // Sort by amount in Dart
      bids.sort((a, b) => b.amount.compareTo(a.amount));
      return bids;
    });
  }

  // ✅ GET USER'S BIDS - Real-time updates (NO INDEX NEEDED)
  Stream<List<BidModel>> getUserBids(String userId) {
    return _firestore
        .collection('bids')
        .where('bidderId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final bids =
          snapshot.docs.map((doc) => BidModel.fromFirestore(doc)).toList();
      // Sort by timestamp in Dart
      bids.sort((a, b) => (b.timestamp ?? DateTime.now())
          .compareTo(a.timestamp ?? DateTime.now()));
      return bids;
    });
  }

  // ✅ GET USER'S WINNING BIDS - NO INDEX NEEDED
  Stream<List<BidModel>> getUserWinningBids(String userId) {
    return _firestore
        .collection('bids')
        .where('bidderId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      // Filter winning bids in Dart instead of Firestore query
      final bids = snapshot.docs
          .map((doc) => BidModel.fromFirestore(doc))
          .where((bid) => bid.isWinning == true)
          .toList();
      // Sort by timestamp in Dart
      bids.sort((a, b) => (b.timestamp ?? DateTime.now())
          .compareTo(a.timestamp ?? DateTime.now()));
      return bids;
    });
  }
}
