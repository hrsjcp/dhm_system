import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ConfigureDBHandler {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'configure_data.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE configure_data (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            recipientName TEXT,
            recipientNumber TEXT,
            messageTime TEXT,
            messageRetime TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertData(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('configure_data', data);
  }

  Future<List<Map<String, dynamic>>> getAllData() async {
    final db = await database;
    return await db.query('configure_data');
  }

  Future<int> updateData(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('configure_data', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteData(int id) async {
    final db = await database;
    return await db.delete('configure_data', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllConfigureData() async {
    final db = await database;
    return await db.delete('configure_data');
  }
}
