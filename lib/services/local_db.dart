import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo.dart';

class LocalDb {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb('todo.db');
    return _database!;
  }

  Future<Database> _initDb(String dbName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE todo (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            done INTEGER NOT NULL,
            date TEXT NOT NULL,
            accountId INTEGER NOT NULL,
            updatedAt TEXT NOT NULL,
            syncStatus TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insert(Todo t) async {
    final db = await database;
    return await db.insert('todo', {
      'title': t.title,
      'done': t.done ? 1 : 0,
      'date': t.date.toIso8601String(),
      'accountId': t.accountId,
      'updatedAt': t.updatedAt.toIso8601String(),
      'syncStatus': t.syncStatus,
    });
  }

  Future<int> update(Todo t) async {
    final db = await database;
    return await db.update(
      'todo',
      {
        'title': t.title,
        'done': t.done ? 1 : 0,
        'date': t.date.toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'syncStatus': t.syncStatus,
      },
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> delete(int? id) async {
    if (id == null) return 0;
    final db = await database;
    return await db.delete('todo', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Todo>> getAll(int accountId) async {
    final db = await database;
    final result = await db.query('todo', where: 'accountId = ?', whereArgs: [accountId]);
    return result.map((json) {
      return Todo(
        id: json['id'] as int?,
        title: json['title'] as String,
        done: (json['done'] as int) == 1,
        date: DateTime.parse(json['date'] as String),
        accountId: json['accountId'] as int,
        syncStatus: json['syncStatus'] as String,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
    }).toList();
  }

  Future<List<Todo>> getPending(int accountId) async {
    final all = await getAll(accountId);
    return all.where((t) => t.syncStatus != 'synced').toList();
  }
}
