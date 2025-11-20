import 'package:cloud_firestore/cloud_firestore.dart';

class SalesModel {
  final String id;
  final String auctionId;
  final String sellerId;
  final String buyerId;
  final String buyerName;
  final double finalPrice;
  final double commission;
  final double netAmount;
  final String status; // 'pending', 'paid', 'completed', 'refunded'
  final DateTime soldAt;
  final DateTime? paidAt;

  SalesModel({
    required this.id,
    required this.auctionId,
    required this.sellerId,
    required this.buyerId,
    required this.buyerName,
    required this.finalPrice,
    required this.commission,
    required this.netAmount,
    required this.status,
    required this.soldAt,
    this.paidAt,
  });

  factory SalesModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SalesModel(
      id: doc.id,
      auctionId: data['auctionId'] ?? '',
      sellerId: data['sellerId'] ?? '',
      buyerId: data['buyerId'] ?? '',
      buyerName: data['buyerName'] ?? '',
      finalPrice: (data['finalPrice'] ?? 0).toDouble(),
      commission: (data['commission'] ?? 0).toDouble(),
      netAmount: (data['netAmount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      soldAt: (data['soldAt'] as Timestamp).toDate(),
      paidAt: data['paidAt'] != null 
          ? (data['paidAt'] as Timestamp).toDate() 
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'auctionId': auctionId,
      'sellerId': sellerId,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'finalPrice': finalPrice,
      'commission': commission,
      'netAmount': netAmount,
      'status': status,
      'soldAt': Timestamp.fromDate(soldAt),
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
    };
  }
}
