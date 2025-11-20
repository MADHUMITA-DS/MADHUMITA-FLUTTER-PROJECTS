class Product {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final double price; // Not String
  final String category;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,

  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      imageUrl: map['imageUrl'],
      price: map['price']?.toDouble() ?? 0.0,
      category: map['category'] ?? 'Uncategorized',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'category': category,
    };
  }
}
