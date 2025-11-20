import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com'; // Demo API
  static const Duration timeout = Duration(seconds: 10);

  static Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Demo: Fetch subscription templates from API
  static Future<List<Map<String, dynamic>>> fetchPopularSubscriptions() async {
    try {
      if (!await hasInternetConnection()) {
        throw Exception('No internet connection');
      }

      final response = await http
          .get(Uri.parse('$baseUrl/posts?_limit=10'))
          .timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) {
          return {
            'id': item['id'],
            'serviceName': 'Service ${item['id']}',
            'planType': 'Monthly',
            'amount': (item['id'] * 2.99).toString(),
            'description': item['title'],
            'category': 'Entertainment',
            'popular': true,
          };
        }).toList();
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  // Demo: Fetch currency exchange rates
  static Future<Map<String, double>> fetchExchangeRates() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate API call
    return {
      'USD': 1.0,
      'EUR': 0.85,
      'GBP': 0.73,
      'INR': 74.5,
      'JPY': 110.0,
    };
  }

  // Demo: Sync data with cloud
  static Future<bool> syncSubscriptions(List<Map<String, dynamic>> subscriptions) async {
    try {
      if (!await hasInternetConnection()) {
        return false;
      }

      // Simulate API call to sync data
      await Future.delayed(const Duration(seconds: 2));
      
      // In real app, you would send data to your backend
      print('Syncing ${subscriptions.length} subscriptions to cloud...');
      
      return true;
    } catch (e) {
      return false;
    }
  }
} 