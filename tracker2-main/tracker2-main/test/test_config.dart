/// Test configuration and helper functions

class TestConfig {
  // Mock data for testing
  static final mockCryptoList = [
    {
      'id': 'bitcoin',
      'name': 'Bitcoin',
      'symbol': 'btc',
      'current_price': 43250.75,
      'price_change_percentage_24h': 2.45,
      'image': 'https://assets.coingecko.com/coins/images/1/large/bitcoin.png',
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

  // Mock user data
  static final mockUser = {
    'id': '550e8400-e29b-41d4-a716-446655440000',
    'email': 'test@example.com',
    'user_metadata': {
      'full_name': 'Test User',
    },
  };

  // Test credentials
  static const testEmail = 'test@example.com';
  static const testPassword = 'testPassword123';
  static const testName = 'Test User';

  // API endpoints
  static const baseUrl = 'https://api.coingecko.com/api/v3';
  static const marketsEndpoint = '/coins/markets';
  static const searchEndpoint = '/search';
  static const detailEndpoint = '/coins';
  static const chartEndpoint = '/market_chart';
}
