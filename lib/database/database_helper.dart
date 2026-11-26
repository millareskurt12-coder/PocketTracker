import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databaseFolder = await getDatabasesPath();
    final databasePath = join(databaseFolder, 'pocket_tracker.db');

    _database = await openDatabase(
      databasePath,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createUsersAndSessions(db);
        await _createTransactions(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createTransactions(db);
        }
      },
    );

    return _database!;
  }

  Future<int> insertUser({
    required String fullName,
    required String email,
    required String passwordHash,
  }) async {
    final db = await database;
    return db.insert('users', {
      'fullName': fullName,
      'email': email,
      'passwordHash': passwordHash,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, Object?>?> findUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> findUserById(int id) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> saveSession(int userId) async {
    final db = await database;
    await db.insert('sessions', {
      'id': 1,
      'userId': userId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int?> getSessionUserId() async {
    final db = await database;
    final rows = await db.query(
      'sessions',
      columns: ['userId'],
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['userId'] as int;
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('sessions', where: 'id = ?', whereArgs: [1]);
  }

  Future<List<Map<String, Object?>>> getTransactionsForUser(int userId) async {
    final db = await database;
    return db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
  }

  Future<int> insertTransaction(Map<String, Object?> values) async {
    final db = await database;
    return db.insert('transactions', values);
  }

  Future<int> updateTransaction(
    int id,
    int userId,
    Map<String, Object?> values,
  ) async {
    final db = await database;
    return db.update(
      'transactions',
      values,
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  Future<int> deleteTransaction(int id, int userId) async {
    final db = await database;
    return db.delete(
      'transactions',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  Future<void> _createUsersAndSessions(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        passwordHash TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        userId INTEGER NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _createTransactions(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }
}
