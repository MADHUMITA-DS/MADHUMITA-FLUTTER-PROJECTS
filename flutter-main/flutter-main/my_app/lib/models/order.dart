class Order {
  final String id;
  final String userId;
  final double total;
  final List<Map<String, dynamic>> items;
  final String status; // pending, accepted, shipped, delivered
  final DateTime createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.total,
    required this.items,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'total': total,
      'items': items,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
