import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('apprentissage.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final path = join(appDir.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        current_week INTEGER NOT NULL,
        last_tet_score REAL NOT NULL
      )
    ''');
    
    // Initializer la progression par défaut à la semaine 1
    await db.insert('user_progress', {
      'current_week': 1,
      'last_tet_score': 0.0,
    });
  }

  Future<Map<String, dynamic>> getUserProgress() async {
    final db = await instance.database;
    final result = await db.query('user_progress', limit: 1);
    
    if (result.isNotEmpty) {
      return result.first;
    } else {
      return {
        'current_week': 1,
        'last_tet_score': 0.0,
      };
    }
  }

  Future<int> updateProgress(int week, double tetScore) async {
    final db = await instance.database;
    return await db.update(
      'user_progress',
      {
        'current_week': week,
        'last_tet_score': tetScore,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}
