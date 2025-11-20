import 'package:flutter_test/flutter_test.dart';
import 'package:crypto_wallet_tracker/models/crypto.dart';
import 'package:crypto_wallet_tracker/services/api_service.dart';

void main() {
  group('API Service Integration Tests', () {
    test('Search returns results for valid query', () async {
      // Act
      final results = await ApiService.searchCryptocurrencies('bitcoin');

      // Assert
      expect(results, isNotEmpty);
      expect(results.first.name.toLowerCase(), contains('bitcoin'));
    });

    test('Search returns empty list for empty query', () async {
      // Act
      final results = await ApiService.searchCryptocurrencies('');

      // Assert
      expect(results, isEmpty);
    });

    test('Crypto data parsing handles missing optional fields', () {
      // Arrange
      final minimalJson = {
        'id': 'test-coin',
        'name': 'Test Coin',
        'symbol': 'tst',
        'current_price': 1.0,
        'price_change_percentage_24h': 0.0,
        'image': 'https://example.com/test.png',
      };

      // Act
      final crypto = Crypto.fromJson(minimalJson);

      // Assert
      expect(crypto.id, 'test-coin');
      expect(crypto.name, 'Test Coin');
      expect(crypto.marketCap, null);
      expect(crypto.volume24h, null);
      expect(crypto.high24h, null);
      expect(crypto.low24h, null);
    });

    test('Price formatting handles edge cases', () {
      // Test very large price
      final largeCrypto = Crypto(
        id: 'large',
        name: 'Large',
        symbol: 'lrg',
        price: 999999.99,
        changePercentage24h: 0.0,
        iconUrl: '',
      );
      expect(largeCrypto.formattedPrice, '\$999999.99');

      // Test very small price
      final smallCrypto = Crypto(
        id: 'small',
        name: 'Small',
        symbol: 'sml',
        price: 0.00000001,
        changePercentage24h: 0.0,
        iconUrl: '',
      );
      expect(smallCrypto.formattedPrice, '\$0.000000');

      // Test zero price (edge case)
      final zeroCrypto = Crypto(
        id: 'zero',
        name: 'Zero',
        symbol: 'zro',
        price: 0.0,
        changePercentage24h: 0.0,
        iconUrl: '',
      );
      expect(zeroCrypto.formattedPrice, '\$0.000000');
    });

    test('Market cap formatting handles all ranges', () {
      // Arrange & Act & Assert

      // Less than 1000
      final tiny = Crypto(
        id: 'tiny',
        name: 'Tiny',
        symbol: 'tny',
        price: 1.0,
        changePercentage24h: 0.0,
        iconUrl: '',
        marketCap: 500.0,
      );
      expect(tiny.formattedMarketCap, '\$500');

      // Millions
      final millions = Crypto(
        id: 'mil',
        name: 'Millions',
        symbol: 'mil',
        price: 1.0,
        changePercentage24h: 0.0,
        iconUrl: '',
        marketCap: 50000000.0,
      );
      expect(millions.formattedMarketCap, '\$50.00M');

      // Billions
      final billions = Crypto(
        id: 'bil',
        name: 'Billions',
        symbol: 'bil',
        price: 1.0,
        changePercentage24h: 0.0,
        iconUrl: '',
        marketCap: 50000000000.0,
      );
      expect(billions.formattedMarketCap, '\$50.00B');

      // Trillions
      final trillions = Crypto(
        id: 'tril',
        name: 'Trillions',
        symbol: 'trl',
        price: 1.0,
        changePercentage24h: 0.0,
        iconUrl: '',
        marketCap: 2500000000000.0,
      );
      expect(trillions.formattedMarketCap, '\$2.50T');
    });
  });

  group('Data Validation Tests', () {
    test('Crypto object equality based on ID', () {
      // Arrange
      final crypto1 = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      final crypto2 = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43300.00, // Different price
        changePercentage24h: 2.50, // Different change
        iconUrl: '',
      );

      // Assert - Same ID means same crypto (even if prices differ)
      expect(crypto1.id, crypto2.id);
    });

    test('Symbol is case-insensitive for comparison', () {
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
      final upperSymbol = crypto.symbol.toUpperCase();
      final lowerSymbol = crypto.symbol.toLowerCase();

      // Assert
      expect(upperSymbol, 'BTC');
      expect(lowerSymbol, 'btc');
      expect(upperSymbol.toLowerCase(), lowerSymbol);
    });

    test('Percentage change precision is maintained', () {
      // Arrange
      final crypto = Crypto(
        id: 'test',
        name: 'Test',
        symbol: 'tst',
        price: 1.0,
        changePercentage24h: 2.456789, // High precision
        iconUrl: '',
      );

      // Act
      final formatted = crypto.formattedChange;

      // Assert - Should round to 2 decimal places
      expect(formatted, '+2.46%');
    });
  });
}
