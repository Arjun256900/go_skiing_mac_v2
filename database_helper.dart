import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("go_skiing_mac_v2.db");
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
  CREATE TABLE rankings(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    coins INTEGER NOT NULL,
    time INTEGER NOT NULL,
    obstacles INTEGER NOT NULL
  );
''');
  }

  Future<List<Map<String, dynamic>>> getRankings() async {
    final db = await instance.database;
    return await db.query('rankings', orderBy: 'time DESC');
  }

  Future<int> insertRankign(Map<String, dynamic> rankingMap) async {
    final db = await instance.database;
    return await db.insert('rankings', rankingMap);
  }
}
