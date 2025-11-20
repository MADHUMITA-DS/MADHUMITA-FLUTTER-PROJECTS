import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AdminDatabaseHelper {
  static final AdminDatabaseHelper _instance = AdminDatabaseHelper._internal();
  factory AdminDatabaseHelper() => _instance;
  AdminDatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'admin.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE admins(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');

        // Insert default admin user (for demo)
        await db.insert('admins', {
          'username': 'admin',
          'password': 'admin123'  // NOTE: Hash in real app
        });
      },
    );
  }

  Future<bool> validateAdmin(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'admins',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }
}
