import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:dhm_system/services/AuthService.dart';

class AuthDBHandler {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'user_data.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_data (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT,
            password TEXT,
            role TEXT,
            short_description TEXT,
            phone TEXT,
            address TEXT,
            status TEXT,
            created_at TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertUserData(Map<String, dynamic> data) async {
    final db = await database;
    List<Map<String, dynamic>> userData = await getAllData();
    if (userData.isEmpty) {
      print('Inserting new user data: $data');
      return await db.insert('user_data', data);
    } else {
      print('User data already exists. Skipping insertion.');
      print(userData);
      final existingId = userData.first['id'];
      if (existingId is int) {
        return existingId;
      }
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> getAllData() async {
    final db = await database;
    return await db.query('user_data');
  }

  Future<int> updateData(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('user_data', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteData(int id) async {
    final db = await database;
    return await db.delete('user_data', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getUserByEmailAndPassword(String email, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      'user_data',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<bool> loginUser(String email, String password) async {
    final user = await getUserByEmailAndPassword(email, password);
    if (user != null) {
      print('Login successful for user: ${user['name']}');
      await SaveLogin(email);
      return true;
    } else {
      print('Login failed for email: $email');
      return false;
    }
  }
}
