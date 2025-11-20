import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/crypto.dart';

class ApiService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';
  static const String _cacheKey = 'cached_cryptos';
  static const String _cacheTimeKey = 'cache_time';
  static const Duration cacheExpiry = Duration(minutes: 5);

  static Future<List<Crypto>> getCryptocurrencies() async {
    try {
      // Check cache first
      final cachedData = await _getCachedData();
      if (cachedData != null) {
        return cachedData;
      }

      // Fetch from API
      final response = await http.get(
        Uri.parse(
            '$baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=50&page=1&sparkline=false'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final List<Crypto> cryptos =
            data.map((json) => Crypto.fromJson(json)).toList();

        // Cache the data
        await _cacheData(cryptos);

        return cryptos;
      } else {
        throw Exception(
            'Failed to load cryptocurrencies: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      // Try to return cached data even if expired
      final cachedData = await _getCachedData(ignoreExpiry: true);
      if (cachedData != null) {
        return cachedData;
      }
      throw Exception('Failed to load data and no cache available');
    }
  }

  static Future<Crypto?> getCryptocurrency(String id) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/coins/$id?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=false'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Crypto.fromDetailJson(data);
      } else {
        throw Exception('Failed to load cryptocurrency details');
      }
    } catch (e) {
      print('API Error: $e');
      return null;
    }
  }

  static Future<List<List<double>>> getMarketChart(
      String id, String days) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/coins/$id/market_chart?vs_currency=usd&days=$days'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> prices = data['prices'];

        return prices
            .map<List<double>>((price) => [
                  (price[0] as num).toDouble(),
                  (price[1] as num).toDouble(),
                ])
            .toList();
      } else {
        throw Exception('Failed to load market chart data');
      }
    } catch (e) {
      print('Chart API Error: $e');
      return [];
    }
  }

  static Future<List<Crypto>> searchCryptocurrencies(String query) async {
    if (query.isEmpty) return [];

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?query=$query'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> coins = data['coins'];

        // Get detailed market data for first 10 results
        final List<String> ids =
            coins.take(10).map((coin) => coin['id'] as String).toList();
        if (ids.isEmpty) return [];

        final marketResponse = await http.get(
          Uri.parse(
              '$baseUrl/coins/markets?vs_currency=usd&ids=${ids.join(',')}&order=market_cap_desc&sparkline=false'),
          headers: {'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 10));

        if (marketResponse.statusCode == 200) {
          final List<dynamic> marketData = json.decode(marketResponse.body);
          return marketData.map((json) => Crypto.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Search API Error: $e');
      return [];
    }
  }

  // Cache management
  static Future<List<Crypto>?> _getCachedData(
      {bool ignoreExpiry = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cacheKey);
      final cacheTime = prefs.getInt(_cacheTimeKey) ?? 0;

      if (cachedJson != null) {
        if (ignoreExpiry ||
            DateTime.now().millisecondsSinceEpoch - cacheTime <
                cacheExpiry.inMilliseconds) {
          final List<dynamic> data = json.decode(cachedJson);
          return data.map((json) => Crypto.fromJson(json)).toList();
        }
      }
    } catch (e) {
      print('Cache read error: $e');
    }
    return null;
  }

  static Future<void> _cacheData(List<Crypto> cryptos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonData =
          json.encode(cryptos.map((crypto) => crypto.toJson()).toList());
      await prefs.setString(_cacheKey, jsonData);
      await prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Cache write error: $e');
    }
  }

  static Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheTimeKey);
    } catch (e) {
      print('Cache clear error: $e');
    }
  }
}
