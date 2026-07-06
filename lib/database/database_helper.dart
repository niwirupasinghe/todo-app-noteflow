import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todos.db');
    return _database!;
  }
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        isCompleted INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        priority INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }
  Future<Todo> createTodo(Todo todo) async {
    final db = await instance.database;
    final id = await db.insert('todos', todo.toMap());
    return todo..id = id;
  }
  Future<List<Todo>> getAllTodos() async {
    final db = await instance.database;
    final result = await db.query('todos', orderBy: 'priority DESC, id DESC');
    return result.map((map) => Todo.fromMap(map)).toList();
  }
  Future<int> updateTodo(Todo todo) async {
    final db = await instance.database;
    return db.update('todos', todo.toMap(), where: 'id = ?', whereArgs: [todo.id]);
  }
  Future<int> deleteTodo(int id) async {
    final db = await instance.database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
  Future<List<Todo>> searchTodos(String query) async {
    final db = await instance.database;
    final result = await db.query(
      'todos',
      where: 'title LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return result.map((map) => Todo.fromMap(map)).toList();
  }
  Future<Map<String, int>> getStats() async {
    final db = await instance.database;
    final total = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM todos')) ?? 0;
    final completed = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM todos WHERE isCompleted = 1')) ?? 0;
    return {'total': total, 'completed': completed};
  }
}
