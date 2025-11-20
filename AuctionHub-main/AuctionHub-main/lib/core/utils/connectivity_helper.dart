import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityHelper {
  static final Connectivity _connectivity = Connectivity();

  // Get current connectivity status
  static Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();

      // Check if any connection is available (not none)
      if (result.contains(ConnectivityResult.none)) {
        debugPrint('❌ No internet connection');
        return false;
      }

      debugPrint('✅ Connected via: ${result.join(", ")}');
      return true;
    } catch (e) {
      debugPrint('❌ Error checking connectivity: $e');
      return false;
    }
  }

  // Get connectivity stream
  static Stream<List<ConnectivityResult>> get connectivityStream {
    return _connectivity.onConnectivityChanged;
  }

  // Check specific connection type
  static Future<bool> hasWifi() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result.contains(ConnectivityResult.wifi);
    } catch (e) {
      debugPrint('❌ Error checking WiFi: $e');
      return false;
    }
  }

  static Future<bool> hasMobile() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result.contains(ConnectivityResult.mobile);
    } catch (e) {
      debugPrint('❌ Error checking mobile data: $e');
      return false;
    }
  }

  // Get connection type as string
  static Future<String> getConnectionType() async {
    try {
      final result = await _connectivity.checkConnectivity();

      if (result.contains(ConnectivityResult.none)) {
        return 'No Connection';
      }

      if (result.contains(ConnectivityResult.wifi)) {
        return 'WiFi';
      }

      if (result.contains(ConnectivityResult.mobile)) {
        return 'Mobile Data';
      }

      if (result.contains(ConnectivityResult.ethernet)) {
        return 'Ethernet';
      }

      return 'Connected';
    } catch (e) {
      debugPrint('❌ Error getting connection type: $e');
      return 'Unknown';
    }
  }

  // Listen to connectivity changes with callback
  static void listenToConnectivity(
      Function(bool isConnected) onConnectivityChanged) {
    connectivityStream.listen((result) {
      final hasConnection = !result.contains(ConnectivityResult.none);
      onConnectivityChanged(hasConnection);

      if (hasConnection) {
        debugPrint('✅ Internet connection restored: ${result.join(", ")}');
      } else {
        debugPrint('❌ Internet connection lost');
      }
    });
  }
}
