import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  // Database name and version
  static const String dbName = "expense_tracker.db";
  static const int dbVersion = 1;

  // Transactions Table
  static const String tableTransaction = "transactions";
  static const String colId = "id";
  static const String colTitle = "title"; // description
  static const String colAmount = "amount";
  static const String colDate = "date";
  static const String colType = "type"; // Income / Expense
  static const String colCategory = "category"; // Food, Travel, etc.

  // Users Table
  static const String tableUsers = "users";
  static const String colUserId = "id";
  static const String colUsername = "username";
  static const String colEmail = "email";
  static const String colPassword = "password";

  // Initialize DB
  static Future<Database> initDB() async {
    if (_db != null) return _db!;

    String path = join(await getDatabasesPath(), dbName);
    _db = await openDatabase(
      path,
      version: dbVersion,
      onCreate: (db, version) async {
        // Transactions Table
        await db.execute('''
          CREATE TABLE $tableTransaction(
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colTitle TEXT,
            $colAmount REAL,
            $colDate TEXT,
            $colType TEXT,
            $colCategory TEXT
          )
        ''');

        // Users Table
        await db.execute('''
          CREATE TABLE $tableUsers(
            $colUserId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colUsername TEXT,
            $colEmail TEXT UNIQUE,
            $colPassword TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  // ================== TRANSACTION FUNCTIONS ==================
  static Future<int> insertTransaction(Map<String, dynamic> data) async {
    final db = await initDB();
    return await db.insert(tableTransaction, data);
  }

  static Future<List<Map<String, dynamic>>> getTransactions() async {
    final db = await initDB();
    return await db.query(tableTransaction, orderBy: "$colDate DESC");
  }

  // ================== USER FUNCTIONS ==================
  static Future<int> registerUser(Map<String, dynamic> user) async {
    final db = await initDB();
    return await db.insert(tableUsers, user);
  }

  static Future<Map<String, dynamic>?> loginUser(
    String email,
    String password,
  ) async {
    final db = await initDB();
    final res = await db.query(
      tableUsers,
      where: "$colEmail = ? AND $colPassword = ?",
      whereArgs: [email, password],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  // ================== UPDATE USER ==================
  static Future<int> updateUser(Map<String, dynamic> user) async {
    final db = await initDB();
    return await db.update(
      tableUsers,
      user,
      where: "$colUserId = ?",
      whereArgs: [user[colUserId]],
    );
  }
}
