import '../models/crypto.dart';

class Constants {
  // App Info
  static const String appName = 'Crypto Wallet Tracker';
  static const String appVersion = '1.0.0';

  // API URLs (for future use)
  static const String baseApiUrl = 'https://api.coingecko.com/api/v3';
  static const String coinsMarketUrl = '/coins/markets';

  // Dummy Data - Easy to replace with API data later
  static List<Crypto> getDummyCryptos() {
    return [
      Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'BTC',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: 'assets/images/bitcoin.png',
      ),
      Crypto(
        id: 'ethereum',
        name: 'Ethereum',
        symbol: 'ETH',
        price: 2580.30,
        changePercentage24h: -1.23,
        iconUrl: 'assets/images/ethereum.png',
      ),
      Crypto(
        id: 'binancecoin',
        name: 'BNB',
        symbol: 'BNB',
        price: 298.45,
        changePercentage24h: 0.87,
        iconUrl: 'assets/images/bnb.png',
      ),
      Crypto(
        id: 'cardano',
        name: 'Cardano',
        symbol: 'ADA',
        price: 0.4512,
        changePercentage24h: -3.15,
        iconUrl: 'assets/images/cardano.png',
      ),
      Crypto(
        id: 'solana',
        name: 'Solana',
        symbol: 'SOL',
        price: 98.76,
        changePercentage24h: 5.42,
        iconUrl: 'assets/images/solana.png',
      ),
      Crypto(
        id: 'polkadot',
        name: 'Polkadot',
        symbol: 'DOT',
        price: 6.82,
        changePercentage24h: 1.89,
        iconUrl: 'assets/images/polkadot.png',
      ),
      Crypto(
        id: 'dogecoin',
        name: 'Dogecoin',
        symbol: 'DOGE',
        price: 0.08245,
        changePercentage24h: -0.56,
        iconUrl: 'assets/images/dogecoin.png',
      ),
      Crypto(
        id: 'avalanche-2',
        name: 'Avalanche',
        symbol: 'AVAX',
        price: 35.67,
        changePercentage24h: 4.21,
        iconUrl: 'assets/images/avalanche.png',
      ),
    ];
  }

  // Formatting helpers
  static String formatPrice(double price) {
    if (price >= 1) {
      return '\$${price.toStringAsFixed(2)}';
    } else {
      return '\$${price.toStringAsFixed(4)}';
    }
  }

  static String formatPercentage(double percentage) {
    return '${percentage >= 0 ? '+' : ''}${percentage.toStringAsFixed(2)}%';
  }
}