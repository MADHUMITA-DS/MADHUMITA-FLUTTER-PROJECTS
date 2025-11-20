import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuctionModel {
  final String id;
  final String sellerId;
  final String sellerName;
  final String title;
  final String description;
  final String category;
  final List<String> images;
  final String? videoUrl;
  final double startingPrice;
  final double currentBid;
  final double? reservePrice;
  final double bidIncrement;
  final int bidCount;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final String? winnerId;
  final Map<String, dynamic>? specifications;
  final DateTime createdAt;

  AuctionModel({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.title,
    required this.description,
    required this.category,
    required this.images,
    this.videoUrl,
    required this.startingPrice,
    required this.currentBid,
    this.reservePrice,
    required this.bidIncrement,
    required this.bidCount,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.winnerId,
    this.specifications,
    required this.createdAt,
  });

  // FIXED: Handle both 'currentBid' and 'currentPrice' field names
  factory AuctionModel.fromFirestore(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map<String, dynamic>;

      // CRITICAL FIX: Try both field names for current price
      final currentBidValue = (data['currentBid'] ??
              data['currentPrice'] ??
              data['startingPrice'] ??
              0)
          .toDouble();

      debugPrint('📄 Parsing auction: ${doc.id}');
      debugPrint('   Title: ${data['title']}');
      debugPrint('   CurrentBid/Price: $currentBidValue');

      return AuctionModel(
        id: doc.id,
        sellerId: data['sellerId'] ?? '',
        sellerName: data['sellerName'] ?? 'Unknown',
        title: data['title'] ?? 'Untitled',
        description: data['description'] ?? '',
        category: data['category'] ?? 'Other',
        images: data['images'] != null ? List<String>.from(data['images']) : [],
        videoUrl: data['videoUrl'],
        startingPrice: (data['startingPrice'] ?? 0).toDouble(),
        currentBid: currentBidValue,
        reservePrice: data['reservePrice']?.toDouble(),
        bidIncrement: (data['bidIncrement'] ?? 10).toDouble(),
        bidCount: data['bidCount'] ?? 0,

        // Safe timestamp conversion
        startTime: data['startTime'] != null
            ? (data['startTime'] as Timestamp).toDate()
            : DateTime.now(),
        endTime: data['endTime'] != null
            ? (data['endTime'] as Timestamp).toDate()
            : DateTime.now().add(const Duration(days: 7)),

        status: data['status'] ?? 'active',
        winnerId: data['winnerId'],
        specifications: data['specifications'],

        createdAt: data['createdAt'] != null
            ? (data['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error parsing auction ${doc.id}: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('Document data: ${doc.data()}');
      rethrow;
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'title': title,
      'description': description,
      'category': category,
      'images': images,
      'videoUrl': videoUrl,
      'startingPrice': startingPrice,
      'currentPrice':
          currentBid, // FIXED: Use 'currentPrice' to match Firestore
      'currentBid': currentBid, // Keep both for compatibility
      'reservePrice': reservePrice,
      'bidIncrement': bidIncrement,
      'bidCount': bidCount,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': status,
      'winnerId': winnerId,
      'specifications': specifications,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AuctionModel copyWith({
    String? id,
    String? sellerId,
    String? sellerName,
    String? title,
    String? description,
    String? category,
    List<String>? images,
    String? videoUrl,
    double? startingPrice,
    double? currentBid,
    double? reservePrice,
    double? bidIncrement,
    int? bidCount,
    DateTime? startTime,
    DateTime? endTime,
    String? status,
    String? winnerId,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
  }) {
    return AuctionModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      images: images ?? this.images,
      videoUrl: videoUrl ?? this.videoUrl,
      startingPrice: startingPrice ?? this.startingPrice,
      currentBid: currentBid ?? this.currentBid,
      reservePrice: reservePrice ?? this.reservePrice,
      bidIncrement: bidIncrement ?? this.bidIncrement,
      bidCount: bidCount ?? this.bidCount,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      winnerId: winnerId ?? this.winnerId,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
