import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../modele/redacteur.dart';

class DatabaseManager {
  static final DatabaseManager instance = DatabaseManager._init();

  static Database? _database;

  DatabaseManager._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('redacteurs.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE redacteurs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');
  }

  //=======================
  // INSERT
  //=======================

  Future<int> insertRedacteur(Redacteur redacteur) async {
    final db = await instance.database;

    return await db.insert(
      'redacteurs',
      redacteur.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //=======================
  // SELECT
  //=======================

  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await instance.database;

    final result = await db.query('redacteurs');

    return result.map((e) => Redacteur.fromMap(e)).toList();
  }

  //=======================
  // UPDATE
  //=======================

  Future<int> updateRedacteur(Redacteur redacteur) async {
    final db = await instance.database;

    return await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  //=======================
  // DELETE
  //=======================

  Future<int> deleteRedacteur(int id) async {
    final db = await instance.database;

    return await db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  //=======================
  // Fermer la base
  //=======================

  Future close() async {
    final db = await instance.database;

    db.close();
  }
}