// ignore: unused_import
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class FavoritesService {
  static final _client = SupabaseService.client;

  // Get user's favorites
  static Future<List<String>> getFavorites() async {
    try {
      final userId = SupabaseService().currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('favorites')
          .select('crypto_id')
          .eq('user_id', userId);

      return (response as List)
          .map((item) => item['crypto_id'] as String)
          .toList();
    } catch (e) {
      print('Error fetching favorites: $e');
      return [];
    }
  }

  // Add to favorites
  static Future<bool> addFavorite({
    required String cryptoId,
    required String cryptoName,
    required String cryptoSymbol,
  }) async {
    try {
      final userId = SupabaseService().currentUser?.id;
      if (userId == null) return false;

      await _client.from('favorites').insert({
        'user_id': userId,
        'crypto_id': cryptoId,
        'crypto_name': cryptoName,
        'crypto_symbol': cryptoSymbol,
      });

      return true;
    } catch (e) {
      print('Error adding favorite: $e');
      return false;
    }
  }

  // Remove from favorites
  static Future<bool> removeFavorite(String cryptoId) async {
    try {
      final userId = SupabaseService().currentUser?.id;
      if (userId == null) return false;

      await _client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('crypto_id', cryptoId);

      return true;
    } catch (e) {
      print('Error removing favorite: $e');
      return false;
    }
  }

  // Check if crypto is favorite
  static Future<bool> isFavorite(String cryptoId) async {
    try {
      final userId = SupabaseService().currentUser?.id;
      if (userId == null) return false;

      final response = await _client
          .from('favorites')
          .select('id')
          .eq('user_id', userId)
          .eq('crypto_id', cryptoId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }
}
