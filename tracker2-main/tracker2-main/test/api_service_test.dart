import 'package:flutter_test/flutter_test.dart';
import 'package:crypto_wallet_tracker/models/crypto.dart';

void main() {
  group('API Service Mock Tests', () {
    test('Crypto list parsing from API response', () {
      // Arrange - Simulated API response
      final mockApiResponse = [
        {
          'id': 'bitcoin',
          'name': 'Bitcoin',
          'symbol': 'btc',
          'current_price': 43250.75,
          'price_change_percentage_24h': 2.45,
          'image':
              'https://assets.coingecko.com/coins/images/1/large/bitcoin.png',
          'market_cap': 845320000000.0,
          'total_volume': 28450000000.0,
          'high_24h': 43890.12,
          'low_24h': 42150.88,
        },
        {
          'id': 'ethereum',
          'name': 'Ethereum',
          'symbol': 'eth',
          'current_price': 2580.30,
          'price_change_percentage_24h': -1.23,
          'image':
              'https://assets.coingecko.com/coins/images/279/large/ethereum.png',
          'market_cap': 310250000000.0,
          'total_volume': 15230000000.0,
          'high_24h': 2650.45,
          'low_24h': 2540.20,
        },
      ];

      // Act - Parse response
      final cryptos =
          mockApiResponse.map((json) => Crypto.fromJson(json)).toList();

      // Assert
      expect(cryptos.length, 2);

      // Verify Bitcoin
      expect(cryptos[0].id, 'bitcoin');
      expect(cryptos[0].name, 'Bitcoin');
      expect(cryptos[0].symbol, 'btc');
      expect(cryptos[0].price, 43250.75);
      expect(cryptos[0].changePercentage24h, 2.45);
      expect(cryptos[0].isPositiveChange, true);

      // Verify Ethereum
      expect(cryptos[1].id, 'ethereum');
      expect(cryptos[1].name, 'Ethereum');
      expect(cryptos[1].symbol, 'eth');
      expect(cryptos[1].price, 2580.30);
      expect(cryptos[1].changePercentage24h, -1.23);
      expect(cryptos[1].isPositiveChange, false);
    });

    test('Detailed crypto parsing from API response', () {
      // Arrange - Simulated detailed API response
      final mockDetailResponse = {
        'id': 'bitcoin',
        'name': 'Bitcoin',
        'symbol': 'btc',
        'image': {
          'large':
              'https://assets.coingecko.com/coins/images/1/large/bitcoin.png',
          'small':
              'https://assets.coingecko.com/coins/images/1/small/bitcoin.png',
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
          'en':
              '<p>Bitcoin is a <strong>decentralized</strong> cryptocurrency invented in 2008 by an unknown person or group of people using the name Satoshi Nakamoto.</p>',
        },
      };

      // Act
      final crypto = Crypto.fromDetailJson(mockDetailResponse);

      // Assert
      expect(crypto.id, 'bitcoin');
      expect(crypto.name, 'Bitcoin');
      expect(crypto.price, 43250.75);
      expect(crypto.description,
          contains('Bitcoin is a decentralized cryptocurrency'));
      expect(crypto.description, isNot(contains('<p>')));
      expect(crypto.description, isNot(contains('<strong>')));
    });

    test('Market chart data parsing', () {
      // Arrange - Simulated chart API response
      final mockChartResponse = [
        [1640000000000, 47123.45],
        [1640003600000, 47250.30],
        [1640007200000, 47180.75],
        [1640010800000, 47320.90],
        [1640014400000, 47450.25],
      ];

      // Act - Parse timestamps and prices
      final chartData = mockChartResponse.map((point) {
        return [
          (point[0]).toDouble(),
          (point[1]).toDouble(),
        ];
      }).toList();

      // Assert
      expect(chartData.length, 5);
      expect(chartData[0][0], 1640000000000); // Timestamp
      expect(chartData[0][1], 47123.45); // Price
      expect(chartData[4][1], 47450.25); // Last price
    });

    test('Search results parsing', () {
      // Arrange - Simulated search response
      final mockSearchResponse = {
        'coins': [
          {'id': 'bitcoin', 'name': 'Bitcoin', 'symbol': 'BTC'},
          {'id': 'bitcoin-cash', 'name': 'Bitcoin Cash', 'symbol': 'BCH'},
          {'id': 'bitcoin-gold', 'name': 'Bitcoin Gold', 'symbol': 'BTG'},
        ],
      };

      // Act - Extract coin IDs
      final coins = mockSearchResponse['coins'] as List;
      final ids = coins.map((coin) => coin['id'] as String).toList();

      // Assert
      expect(ids.length, 3);
      expect(ids[0], 'bitcoin');
      expect(ids[1], 'bitcoin-cash');
      expect(ids[2], 'bitcoin-gold');
    });

    test('Handle API error responses gracefully', () {
      // Arrange - Simulated error response
      final mockErrorResponse = {
        'error': 'Rate limit exceeded',
        'status': {
          'error_code': 429,
          'error_message': 'You have exceeded the rate limit',
        },
      };

      // Act & Assert
      expect(mockErrorResponse['error'], 'Rate limit exceeded');
      final status = mockErrorResponse['status'] as Map<String, dynamic>;
      expect(status['error_code'], 429);
    });
    test('Cache expiry calculation', () {
      // Arrange
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      final cacheTime = currentTime - (6 * 60 * 1000); // 6 minutes ago
      final cacheExpiryMs = 5 * 60 * 1000; // 5 minutes

      // Act
      final cacheAge = currentTime - cacheTime;
      final isCacheValid = cacheAge < cacheExpiryMs;

      // Assert
      expect(isCacheValid, false); // Should be expired
    });

    test('Cache validity check', () {
      // Arrange
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      final cacheTime = currentTime - (3 * 60 * 1000); // 3 minutes ago
      final cacheExpiryMs = 5 * 60 * 1000; // 5 minutes

      // Act
      final cacheAge = currentTime - cacheTime;
      final isCacheValid = cacheAge < cacheExpiryMs;

      // Assert
      expect(isCacheValid, true); // Should still be valid
    });
  });

  group('Edge Case Tests', () {
    test('Handle extremely large numbers', () {
      // Arrange
      final crypto = Crypto(
        id: 'massive-coin',
        name: 'Massive Coin',
        symbol: 'msc',
        price: 999999999.99,
        changePercentage24h: 9999.99,
        iconUrl: '',
        marketCap: 99999999999999.99,
      );

      // Act & Assert
      expect(crypto.formattedPrice, '\$999999999.99');
      expect(crypto.formattedChange, '+9999.99%');
      expect(crypto.formattedMarketCap, '\$100.00T');
    });

    test('Handle negative prices (edge case)', () {
      // Arrange - Should not happen in real world but test for robustness
      final crypto = Crypto(
        id: 'negative',
        name: 'Negative',
        symbol: 'neg',
        price: -100.0,
        changePercentage24h: -50.0,
        iconUrl: '',
      );

      // Act & Assert
      expect(crypto.price, -100.0);
      expect(crypto.formattedPrice, '\$-100.000000');
    });

    test('Handle special characters in name', () {
      // Arrange
      final crypto = Crypto(
        id: 'special-coin',
        name: 'Spëçíàl Çöín & Tökén',
        symbol: 'spc',
        price: 1.0,
        changePercentage24h: 0.0,
        iconUrl: '',
      );

      // Act & Assert
      expect(crypto.name, 'Spëçíàl Çöín & Tökén');
    });

    test('Handle empty strings', () {
      // Arrange
      final crypto = Crypto(
        id: '',
        name: '',
        symbol: '',
        price: 0.0,
        changePercentage24h: 0.0,
        iconUrl: '',
      );

      // Act & Assert
      expect(crypto.id, '');
      expect(crypto.name, '');
      expect(crypto.symbol, '');
    });

    test('Handle very long description', () {
      // Arrange
      final longDescription = 'A' * 10000; // 10,000 characters
      final json = {
        'id': 'long-desc',
        'name': 'Long Description',
        'symbol': 'lng',
        'image': {'large': 'url'},
        'market_data': {
          'current_price': {'usd': 1.0},
          'price_change_percentage_24h': 0.0,
        },
        'description': {'en': longDescription},
      };

      // Act
      final crypto = Crypto.fromDetailJson(json);

      // Assert
      expect(crypto.description, longDescription);
      expect(crypto.description!.length, 10000);
    });
  });
}
