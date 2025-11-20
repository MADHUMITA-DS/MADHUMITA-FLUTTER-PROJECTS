class Crypto {
  final String id;
  final String name;
  final String symbol;
  final double price;
  final double changePercentage24h;
  final String iconUrl;
  final double? marketCap;
  final double? volume24h;
  final double? high24h;
  final double? low24h;
  final String? description;

  Crypto({
    required this.id,
    required this.name,
    required this.symbol,
    required this.price,
    required this.changePercentage24h,
    required this.iconUrl,
    this.marketCap,
    this.volume24h,
    this.high24h,
    this.low24h,
    this.description,
  });

  // Factory constructor for market data JSON parsing (from /coins/markets)
  factory Crypto.fromJson(Map<String, dynamic> json) {
    return Crypto(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: json['symbol'] ?? '',
      price: (json['current_price'] ?? 0.0).toDouble(),
      changePercentage24h:
          (json['price_change_percentage_24h'] ?? 0.0).toDouble(),
      iconUrl: json['image'] ?? '',
      marketCap: json['market_cap']?.toDouble(),
      volume24h: json['total_volume']?.toDouble(),
      high24h: json['high_24h']?.toDouble(),
      low24h: json['low_24h']?.toDouble(),
    );
  }

  // Factory constructor for detailed coin data (from /coins/{id})
  factory Crypto.fromDetailJson(Map<String, dynamic> json) {
    final marketData = json['market_data'] ?? {};

    return Crypto(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: json['symbol'] ?? '',
      price: (marketData['current_price']?['usd'] ?? 0.0).toDouble(),
      changePercentage24h:
          (marketData['price_change_percentage_24h'] ?? 0.0).toDouble(),
      iconUrl: json['image']?['large'] ?? json['image']?['small'] ?? '',
      marketCap: marketData['market_cap']?['usd']?.toDouble(),
      volume24h: marketData['total_volume']?['usd']?.toDouble(),
      high24h: marketData['high_24h']?['usd']?.toDouble(),
      low24h: marketData['low_24h']?['usd']?.toDouble(),
      description: json['description']?['en']
          ?.replaceAll(RegExp(r'<[^>]*>'), ''), // Remove HTML tags
    );
  }

  // Convert to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'symbol': symbol,
      'current_price': price,
      'price_change_percentage_24h': changePercentage24h,
      'image': iconUrl,
      'market_cap': marketCap,
      'total_volume': volume24h,
      'high_24h': high24h,
      'low_24h': low24h,
    };
  }

  // Helper methods
  bool get isPositiveChange => changePercentage24h >= 0;

  String get formattedPrice {
    if (price >= 1) {
      return '\$${price.toStringAsFixed(2)}';
    } else if (price >= 0.01) {
      return '\$${price.toStringAsFixed(4)}';
    } else {
      return '\$${price.toStringAsFixed(6)}';
    }
  }

  String get formattedChange {
    return '${changePercentage24h >= 0 ? '+' : ''}${changePercentage24h.toStringAsFixed(2)}%';
  }

  String get formattedMarketCap {
    if (marketCap == null) return 'N/A';
    if (marketCap! >= 1e12) {
      return '\$${(marketCap! / 1e12).toStringAsFixed(2)}T';
    } else if (marketCap! >= 1e9) {
      return '\$${(marketCap! / 1e9).toStringAsFixed(2)}B';
    } else if (marketCap! >= 1e6) {
      return '\$${(marketCap! / 1e6).toStringAsFixed(2)}M';
    } else {
      return '\$${marketCap!.toStringAsFixed(0)}';
    }
  }

  String get formattedVolume {
    if (volume24h == null) return 'N/A';
    if (volume24h! >= 1e9) {
      return '\$${(volume24h! / 1e9).toStringAsFixed(2)}B';
    } else if (volume24h! >= 1e6) {
      return '\$${(volume24h! / 1e6).toStringAsFixed(2)}M';
    } else if (volume24h! >= 1e3) {
      return '\$${(volume24h! / 1e3).toStringAsFixed(2)}K';
    } else {
      return '\$${volume24h!.toStringAsFixed(0)}';
    }
  }
}
