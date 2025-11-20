import 'package:flutter_test/flutter_test.dart';
import 'package:crypto_wallet_tracker/models/crypto.dart';

void main() {
  group('Crypto Model Tests', () {
    test('Parse JSON correctly from market API', () {
      // Arrange
      final json = {
        'id': 'bitcoin',
        'name': 'Bitcoin',
        'symbol': 'btc',
        'current_price': 43250.75,
        'price_change_percentage_24h': 2.45,
        'image': 'https://example.com/bitcoin.png',
        'market_cap': 845320000000.0,
        'total_volume': 28450000000.0,
        'high_24h': 43890.12,
        'low_24h': 42150.88,
      };

      // Act
      final crypto = Crypto.fromJson(json);

      // Assert
      expect(crypto.id, 'bitcoin');
      expect(crypto.name, 'Bitcoin');
      expect(crypto.symbol, 'btc');
      expect(crypto.price, 43250.75);
      expect(crypto.changePercentage24h, 2.45);
      expect(crypto.marketCap, 845320000000.0);
      expect(crypto.volume24h, 28450000000.0);
      expect(crypto.high24h, 43890.12);
      expect(crypto.low24h, 42150.88);
    });

    test('Parse JSON from detailed API correctly', () {
      // Arrange
      final json = {
        'id': 'bitcoin',
        'name': 'Bitcoin',
        'symbol': 'btc',
        'image': {
          'large': 'https://example.com/bitcoin-large.png',
          'small': 'https://example.com/bitcoin-small.png',
        },
        'market_data': {
          'current_price': {'usd': 43250.75},
          'price_change_percentage_24h': 2.45,
          'market_cap': {'usd': 845320000000.0},
          'total_volume': {'usd': 28450000000.0},
          'high_24h': {'usd': 43890.12},
          'low_24h': {'usd': 42150.88},
        },
        'description': {
          'en': '<p>Bitcoin is a cryptocurrency</p>',
        },
      };

      // Act
      final crypto = Crypto.fromDetailJson(json);

      // Assert
      expect(crypto.id, 'bitcoin');
      expect(crypto.name, 'Bitcoin');
      expect(crypto.symbol, 'btc');
      expect(crypto.price, 43250.75);
      expect(crypto.description, 'Bitcoin is a cryptocurrency');
    });

    test('Format price correctly for values >= 1', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      final formattedPrice = crypto.formattedPrice;

      // Assert
      expect(formattedPrice, '\$43250.75');
    });

    test('Format price correctly for values between 0.01 and 1', () {
      // Arrange
      final crypto = Crypto(
        id: 'dogecoin',
        name: 'Dogecoin',
        symbol: 'doge',
        price: 0.0825,
        changePercentage24h: -0.56,
        iconUrl: '',
      );

      // Act
      final formattedPrice = crypto.formattedPrice;

      // Assert
      expect(formattedPrice, '\$0.0825');
    });

    test('Format price correctly for values < 0.01', () {
      // Arrange
      final crypto = Crypto(
        id: 'shiba',
        name: 'Shiba Inu',
        symbol: 'shib',
        price: 0.000008245,
        changePercentage24h: 1.23,
        iconUrl: '',
      );

      // Act
      final formattedPrice = crypto.formattedPrice;

      // Assert
      expect(formattedPrice, '\$0.000008');
    });

    test('isPositiveChange returns true for positive values', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act & Assert
      expect(crypto.isPositiveChange, true);
    });

    test('isPositiveChange returns true for zero', () {
      // Arrange
      final crypto = Crypto(
        id: 'stablecoin',
        name: 'Stable Coin',
        symbol: 'stb',
        price: 1.00,
        changePercentage24h: 0.0,
        iconUrl: '',
      );

      // Act & Assert
      expect(crypto.isPositiveChange, true);
    });

    test('isPositiveChange returns false for negative values', () {
      // Arrange
      final crypto = Crypto(
        id: 'ethereum',
        name: 'Ethereum',
        symbol: 'eth',
        price: 2580.30,
        changePercentage24h: -1.23,
        iconUrl: '',
      );

      // Act & Assert
      expect(crypto.isPositiveChange, false);
    });

    test('Format market cap correctly in billions', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
        marketCap: 845320000000.0,
      );

      // Act
      final formattedMarketCap = crypto.formattedMarketCap;

      // Assert
      expect(formattedMarketCap, '\$845.32B');
    });

    test('Format market cap correctly in millions', () {
      // Arrange
      final crypto = Crypto(
        id: 'small-coin',
        name: 'Small Coin',
        symbol: 'smc',
        price: 1.50,
        changePercentage24h: 0.5,
        iconUrl: '',
        marketCap: 125000000.0,
      );

      // Act
      final formattedMarketCap = crypto.formattedMarketCap;

      // Assert
      expect(formattedMarketCap, '\$125.00M');
    });

    test('Format market cap correctly in trillions', () {
      // Arrange
      final crypto = Crypto(
        id: 'huge-coin',
        name: 'Huge Coin',
        symbol: 'hgc',
        price: 50000.0,
        changePercentage24h: 3.2,
        iconUrl: '',
        marketCap: 1500000000000.0,
      );

      // Act
      final formattedMarketCap = crypto.formattedMarketCap;

      // Assert
      expect(formattedMarketCap, '\$1.50T');
    });

    test('Format volume correctly in billions', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
        volume24h: 28450000000.0,
      );

      // Act
      final formattedVolume = crypto.formattedVolume;

      // Assert
      expect(formattedVolume, '\$28.45B');
    });

    test('Format volume correctly in millions', () {
      // Arrange
      final crypto = Crypto(
        id: 'mid-coin',
        name: 'Mid Coin',
        symbol: 'mid',
        price: 10.0,
        changePercentage24h: 1.0,
        iconUrl: '',
        volume24h: 250000000.0,
      );

      // Act
      final formattedVolume = crypto.formattedVolume;

      // Assert
      expect(formattedVolume, '\$250.00M');
    });

    test('Format volume correctly in thousands', () {
      // Arrange
      final crypto = Crypto(
        id: 'small-coin',
        name: 'Small Coin',
        symbol: 'smc',
        price: 0.50,
        changePercentage24h: 0.1,
        iconUrl: '',
        volume24h: 125000.0,
      );

      // Act
      final formattedVolume = crypto.formattedVolume;

      // Assert
      expect(formattedVolume, '\$125.00K');
    });

    test('Format percentage change correctly for positive', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      final formattedChange = crypto.formattedChange;

      // Assert
      expect(formattedChange, '+2.45%');
    });

    test('Format percentage change correctly for negative', () {
      // Arrange
      final crypto = Crypto(
        id: 'ethereum',
        name: 'Ethereum',
        symbol: 'eth',
        price: 2580.30,
        changePercentage24h: -1.23,
        iconUrl: '',
      );

      // Act
      final formattedChange = crypto.formattedChange;

      // Assert
      expect(formattedChange, '-1.23%');
    });

    test('Handle null market cap gracefully', () {
      // Arrange
      final json = {
        'id': 'bitcoin',
        'name': 'Bitcoin',
        'symbol': 'btc',
        'current_price': 43250.75,
        'price_change_percentage_24h': 2.45,
        'image': 'https://example.com/bitcoin.png',
      };

      // Act
      final crypto = Crypto.fromJson(json);

      // Assert
      expect(crypto.marketCap, null);
      expect(crypto.formattedMarketCap, 'N/A');
    });

    test('Handle null volume gracefully', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Assert
      expect(crypto.volume24h, null);
      expect(crypto.formattedVolume, 'N/A');
    });

    test('Convert to JSON correctly', () {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: 'https://example.com/bitcoin.png',
        marketCap: 845320000000.0,
        volume24h: 28450000000.0,
        high24h: 43890.12,
        low24h: 42150.88,
      );

      // Act
      final json = crypto.toJson();

      // Assert
      expect(json['id'], 'bitcoin');
      expect(json['name'], 'Bitcoin');
      expect(json['symbol'], 'btc');
      expect(json['current_price'], 43250.75);
      expect(json['price_change_percentage_24h'], 2.45);
      expect(json['image'], 'https://example.com/bitcoin.png');
      expect(json['market_cap'], 845320000000.0);
      expect(json['total_volume'], 28450000000.0);
      expect(json['high_24h'], 43890.12);
      expect(json['low_24h'], 42150.88);
    });

    test('Handle HTML tags in description', () {
      // Arrange
      final json = {
        'id': 'bitcoin',
        'name': 'Bitcoin',
        'symbol': 'btc',
        'image': {'large': 'url'},
        'market_data': {
          'current_price': {'usd': 43250.75},
          'price_change_percentage_24h': 2.45,
        },
        'description': {
          'en':
              '<p>Bitcoin is <strong>decentralized</strong> cryptocurrency.</p>',
        },
      };

      // Act
      final crypto = Crypto.fromDetailJson(json);

      // Assert
      expect(crypto.description, 'Bitcoin is decentralized cryptocurrency.');
    });
  });
}
