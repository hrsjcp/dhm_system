import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ActivityDBHandler {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'activity_data.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE activity_data (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            heading TEXT,
            description TEXT,
            time TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertActivity(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('activity_data', data);
  }

  Future<List<Map<String, dynamic>>> getAllData() async {
    final db = await database;
    return await db.query('activity_data');
  }

  Future<int> updateData(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('activity_data', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteData(int id) async {
    final db = await database;
    return await db.delete('activity_data', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllActivityData() async {
    final db = await database;
    return await db.delete('activity_data');
  }
}