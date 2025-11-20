class ApiSubscription {
  final int id;
  final String serviceName;
  final String planType;
  final double amount;
  final String description;
  final String category;
  final bool isPopular;

  ApiSubscription({
    required this.id,
    required this.serviceName,
    required this.planType,
    required this.amount,
    required this.description,
    required this.category,
    required this.isPopular,
  });

  factory ApiSubscription.fromJson(Map<String, dynamic> json) {
    return ApiSubscription(
      id: json['id'],
      serviceName: json['serviceName'],
      planType: json['planType'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      description: json['description'],
      category: json['category'],
      isPopular: json['popular'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'planType': planType,
      'amount': amount,
      'description': description,
      'category': category,
      'popular': isPopular,
    };
  }
}