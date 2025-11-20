// backend/db_helper.dart
// ignore_for_file: avoid_print

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  static Future<Database> initDatabase() async {
    try {
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'subscription_manager.db');
      
      print('Database path: $path');
      
      return await openDatabase(
        path,
        version: 4, // Increased version to force migration
        onCreate: (db, version) async {
          print('Creating database tables...');
          await _createTables(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          print('Upgrading database from $oldVersion to $newVersion');
          await _migrateDatabase(db, oldVersion, newVersion);
        },
        onOpen: (db) {
          print('Database opened successfully');
        },
      );
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  static Future<void> _migrateDatabase(Database db, int oldVersion, int newVersion) async {
    print('Migrating database from version $oldVersion to $newVersion');
    
    if (oldVersion < 4) {
      // Drop and recreate tables to ensure new schema
      await db.execute('DROP TABLE IF EXISTS subscriptions');
      await db.execute('DROP TABLE IF EXISTS users');
      await _createTables(db);
      print('Database migrated to version 4 with new schema');
    }
  }

  static Future<void> _createTables(Database db) async {
    try {
      // Users table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Subscriptions table - UPDATED: Added start_date and is_active columns
      await db.execute('''
        CREATE TABLE IF NOT EXISTS subscriptions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          price REAL NOT NULL,
          cycle TEXT NOT NULL,
          category TEXT NOT NULL,
          payment_method TEXT NOT NULL DEFAULT 'Credit Card',
          start_date TEXT NOT NULL,
          expiry_date TEXT NOT NULL,
          reminder_days INTEGER DEFAULT 2,
          notes TEXT,
          is_active INTEGER DEFAULT 1,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');
      
      print('Database tables created successfully with new schema');
      
      // Verify table structure
      await _verifyTableStructure(db);
    } catch (e) {
      print('Error creating tables: $e');
      rethrow;
    }
  }

  static Future<void> _verifyTableStructure(Database db) async {
    try {
      final tableInfo = await db.rawQuery('PRAGMA table_info(subscriptions)');
      print('=== SUBSCRIPTIONS TABLE STRUCTURE ===');
      for (var column in tableInfo) {
        print('Column: ${column['name']}, Type: ${column['type']}');
      }
      print('=== END TABLE STRUCTURE ===');
    } catch (e) {
      print('Error verifying table structure: $e');
    }
  }

  // User methods
  static Future<int> insertUser(Map<String, dynamic> user) async {
    try {
      final db = await database;
      return await db.insert('users', user);
    } catch (e) {
      print('Error inserting user: $e');
      rethrow;
    }
  }

  // User authentication
  static Future<Map<String, dynamic>?> authenticateUser(String email, String password) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (maps.isNotEmpty) {
        return maps.first;
      }
      return null;
    } catch (e) {
      print('Error authenticating user: $e');
      return null;
    }
  }

  // Get user by ID
  static Future<Map<String, dynamic>?> getUserById(int userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (maps.isNotEmpty) {
        return maps.first;
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Subscription methods - FIXED: Proper column handling
  static Future<int> insertSubscription(Map<String, dynamic> subscription) async {
    try {
      final db = await database;
      
      // Prepare the data with only existing columns
      final Map<String, dynamic> dbSubscription = {
        'user_id': subscription['user_id'],
        'name': subscription['name'],
        'price': subscription['price'],
        'cycle': subscription['cycle'],
        'category': subscription['category'],
        'payment_method': subscription['payment_method'] ?? 'Credit Card',
        'start_date': _convertToIsoString(subscription['start_date']),
        'expiry_date': _convertToIsoString(subscription['expiry_date']),
        'reminder_days': subscription['reminder_days'] ?? 2,
        'notes': subscription['notes'] ?? '',
        'is_active': subscription['is_active'] ?? 1,
        'created_at': _convertToIsoString(subscription['created_at'] ?? DateTime.now()),
      };
      
      print('Inserting subscription with data: $dbSubscription');
      
      final id = await db.insert('subscriptions', dbSubscription);
      print('Subscription inserted with ID: $id');
      return id;
    } catch (e) {
      print('Error inserting subscription: $e');
      rethrow;
    }
  }

  static String _convertToIsoString(dynamic date) {
    if (date is DateTime) {
      return date.toIso8601String();
    } else if (date is String) {
      return date;
    } else {
      return DateTime.now().toIso8601String();
    }
  }

  // Get all subscriptions for a user
  static Future<List<Map<String, dynamic>>> getSubscriptions(int userId) async {
    try {
      print('=== DB HELPER: Getting subscriptions for user $userId ===');
      final db = await database;
      
      final List<Map<String, dynamic>> maps = await db.query(
        'subscriptions',
        where: 'user_id = ? AND is_active = 1',
        whereArgs: [userId],
        orderBy: 'expiry_date ASC',
      );
      
      print('=== DB HELPER: Found ${maps.length} subscriptions for user $userId ===');
      for (var sub in maps) {
        print('Subscription: ${sub['name']}, Price: ${sub['price']}, Expiry: ${sub['expiry_date']}');
      }
      
      final parsedSubscriptions = _parseSubscriptionDates(maps);
      print('✅ Successfully parsed ${parsedSubscriptions.length} subscriptions');
      return parsedSubscriptions;
    } catch (e) {
      print('❌ Error getting subscriptions: $e');
      return [];
    }
  }

  // Get subscriptions expiring in specific days (all users)
  static Future<List<Map<String, dynamic>>> getSubscriptionsExpiringInDays(int days) async {
    try {
      final db = await database;
      final currentDate = DateTime.now();
      final targetDate = currentDate.add(Duration(days: days));
      
      final List<Map<String, dynamic>> maps = await db.query(
        'subscriptions',
        where: 'expiry_date BETWEEN ? AND ? AND is_active = 1',
        whereArgs: [currentDate.toIso8601String(), targetDate.toIso8601String()],
      );

      return _parseSubscriptionDates(maps);
    } catch (e) {
      print('Error getting expiring subscriptions: $e');
      return [];
    }
  }

  // Get subscriptions expiring soon for a specific user
  static Future<List<Map<String, dynamic>>> getExpiringSubscriptions(int userId, int days) async {
    try {
      final db = await database;
      final currentDate = DateTime.now();
      final targetDate = currentDate.add(Duration(days: days));
      
      final List<Map<String, dynamic>> maps = await db.query(
        'subscriptions',
        where: 'user_id = ? AND expiry_date BETWEEN ? AND ? AND is_active = 1',
        whereArgs: [userId, currentDate.toIso8601String(), targetDate.toIso8601String()],
        orderBy: 'expiry_date ASC',
      );

      return _parseSubscriptionDates(maps);
    } catch (e) {
      print('Error getting expiring subscriptions: $e');
      return [];
    }
  }

  // Helper method to parse date strings back to DateTime objects
  static List<Map<String, dynamic>> _parseSubscriptionDates(List<Map<String, dynamic>> subscriptions) {
    final List<Map<String, dynamic>> parsedSubscriptions = [];
    
    for (var subscription in subscriptions) {
      try {
        Map<String, dynamic> parsedSubscription = Map.from(subscription);
        
        // Parse all date fields
        _parseDateField(parsedSubscription, 'expiry_date');
        _parseDateField(parsedSubscription, 'start_date');
        _parseDateField(parsedSubscription, 'created_at');
        
        // Ensure default values
        parsedSubscription['notes'] ??= '';
        parsedSubscription['payment_method'] ??= 'Credit Card';
        parsedSubscription['is_active'] ??= 1;
        parsedSubscription['reminder_days'] ??= 2;
        
        parsedSubscriptions.add(parsedSubscription);
      } catch (e) {
        print('Error processing subscription ${subscription['name']}: $e');
        parsedSubscriptions.add(subscription);
      }
    }
    return parsedSubscriptions;
  }

  static void _parseDateField(Map<String, dynamic> subscription, String fieldName) {
    if (subscription[fieldName] is String) {
      try {
        subscription[fieldName] = DateTime.parse(subscription[fieldName] as String);
      } catch (e) {
        print('Warning: Error parsing $fieldName: ${subscription[fieldName]}');
        // Set fallback dates
        if (fieldName == 'expiry_date') {
          subscription[fieldName] = DateTime.now().add(const Duration(days: 30));
        } else {
          subscription[fieldName] = DateTime.now();
        }
      }
    }
  }

  // Get total monthly cost for a user
  static Future<double> getTotalMonthlyCost(int userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'subscriptions',
        where: 'user_id = ? AND is_active = 1',
        whereArgs: [userId],
      );

      double total = 0.0;
      for (final subscription in maps) {
        final price = subscription['price'] as double;
        final cycle = subscription['cycle'] as String;
        
        if (cycle == 'Monthly') {
          total += price;
        } else if (cycle == 'Yearly') {
          total += price / 12;
        } else if (cycle == 'Weekly') {
          total += price * 4;
        } else if (cycle == 'Daily') {
          total += price * 30;
        } else {
          total += price;
        }
      }
      
      return double.parse(total.toStringAsFixed(2));
    } catch (e) {
      print('Error calculating total monthly cost: $e');
      return 0.0;
    }
  }

  static Future<int> updateSubscription(Map<String, dynamic> subscription) async {
    try {
      final db = await database;
      
      final Map<String, dynamic> dbSubscription = {
        'user_id': subscription['user_id'],
        'name': subscription['name'],
        'price': subscription['price'],
        'cycle': subscription['cycle'],
        'category': subscription['category'],
        'payment_method': subscription['payment_method'] ?? 'Credit Card',
        'start_date': _convertToIsoString(subscription['start_date']),
        'expiry_date': _convertToIsoString(subscription['expiry_date']),
        'reminder_days': subscription['reminder_days'] ?? 2,
        'notes': subscription['notes'] ?? '',
        'is_active': subscription['is_active'] ?? 1,
      };
      
      return await db.update(
        'subscriptions',
        dbSubscription,
        where: 'id = ?',
        whereArgs: [subscription['id']],
      );
    } catch (e) {
      print('Error updating subscription: $e');
      rethrow;
    }
  }

  static Future<int> deleteSubscription(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'subscriptions',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting subscription: $e');
      rethrow;
    }
  }

  // Soft delete subscription
  static Future<int> softDeleteSubscription(int id) async {
    try {
      final db = await database;
      return await db.update(
        'subscriptions',
        {'is_active': 0},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error soft deleting subscription: $e');
      rethrow;
    }
  }

  // Get subscriptions by payment method
  static Future<List<Map<String, dynamic>>> getSubscriptionsByPaymentMethod(int userId, String paymentMethod) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'subscriptions',
        where: 'user_id = ? AND payment_method = ? AND is_active = 1',
        whereArgs: [userId, paymentMethod],
        orderBy: 'expiry_date ASC',
      );
      
      return _parseSubscriptionDates(maps);
    } catch (e) {
      print('Error getting subscriptions by payment method: $e');
      return [];
    }
  }

  // Get payment method statistics
  static Future<Map<String, dynamic>> getPaymentMethodStats(int userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'subscriptions',
        where: 'user_id = ? AND is_active = 1',
        whereArgs: [userId],
      );

      Map<String, double> paymentTotals = {};
      Map<String, int> paymentCounts = {};

      for (final subscription in maps) {
        final paymentMethod = subscription['payment_method'] as String? ?? 'Credit Card';
        final price = subscription['price'] as double;
        
        paymentTotals.update(paymentMethod, (value) => value + price, ifAbsent: () => price);
        paymentCounts.update(paymentMethod, (value) => value + 1, ifAbsent: () => 1);
      }

      return {
        'totals': paymentTotals,
        'counts': paymentCounts,
      };
    } catch (e) {
      print('Error getting payment method stats: $e');
      return {'totals': {}, 'counts': {}};
    }
  }

  // Test database connection
  static Future<bool> testConnection() async {
    try {
      final db = await database;
      await db.rawQuery('SELECT 1');
      print('Database connection test: SUCCESS');
      return true;
    } catch (e) {
      print('Database connection test: FAILED - $e');
      return false;
    }
  }

  // Debug method to check all subscriptions in database
  static Future<void> debugPrintAllSubscriptions() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> allSubs = await db.query('subscriptions');
      print('=== ALL SUBSCRIPTIONS IN DATABASE ===');
      print('Total subscriptions: ${allSubs.length}');
      for (var sub in allSubs) {
        print('ID: ${sub['id']}, UserID: ${sub['user_id']}, Name: ${sub['name']}, Price: ${sub['price']}, Expiry: ${sub['expiry_date']}');
      }
      print('=== END ALL SUBSCRIPTIONS ===');
    } catch (e) {
      print('Error debugging subscriptions: $e');
    }
  }

  // Debug method to check subscriptions for specific user
  static Future<void> debugPrintUserSubscriptions(int userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> userSubs = await db.query(
        'subscriptions',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      print('=== USER $userId SUBSCRIPTIONS ===');
      print('Total subscriptions for user: ${userSubs.length}');
      for (var sub in userSubs) {
        print('ID: ${sub['id']}, Name: ${sub['name']}, Price: ${sub['price']}, Expiry: ${sub['expiry_date']}, Active: ${sub['is_active']}');
      }
      print('=== END USER SUBSCRIPTIONS ===');
    } catch (e) {
      print('Error debugging user subscriptions: $e');
    }
  }

  // Reset database (for testing)
  static Future<void> resetDatabase() async {
    try {
      final db = await database;
      await db.execute('DROP TABLE IF EXISTS subscriptions');
      await db.execute('DROP TABLE IF EXISTS users');
      await _createTables(db);
      print('Database reset successfully');
    } catch (e) {
      print('Error resetting database: $e');
    }
  }

  // Check if database needs migration
  static Future<void> checkDatabaseState() async {
    try {
      final db = await database;
      await _verifyTableStructure(db);
      await debugPrintAllSubscriptions();
    } catch (e) {
      print('Error checking database state: $e');
    }
  }
}