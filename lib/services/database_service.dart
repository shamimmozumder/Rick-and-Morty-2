import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/character_model.dart';

class DatabaseService {

  // Singleton instance
  static final DatabaseService instance =
  DatabaseService._internal();

  DatabaseService._internal();

  // Database reference
  Future<Database>? _databaseFuture;


  // Open Database
  Future<Database> get database {

    return _databaseFuture ??= _initDatabase();
  }


  // Initialize Database
  Future<Database> _initDatabase() async {

    final databaseDirectory = await getDatabasesPath();

    final databasePath = p.join(
      databaseDirectory,
      'character_explorer.db',
    );

    return openDatabase(
      databasePath,

      version: 1,

      onCreate: (db, version) async {

        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            status TEXT NOT NULL,
            species TEXT NOT NULL,
            type TEXT NOT NULL,
            gender TEXT NOT NULL,
            origin_name TEXT NOT NULL,
            origin_url TEXT NOT NULL,
            location_name TEXT NOT NULL,
            location_url TEXT NOT NULL,
            image TEXT NOT NULL,
            episode TEXT NOT NULL,
            url TEXT NOT NULL,
            created TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Insert Favorite
  Future<void> insertFavorite(
      CharacterModel character,
      ) async {

    final db = await database;

    await db.insert(
      'favorites',
      character.toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get All Favorites
  Future<List<CharacterModel>> getFavorites() async {

    final db = await database;

    final result = await db.query(
      'favorites',
      orderBy: 'name ASC',
    );

    return result.map((map) {
      return CharacterModel.fromDatabaseMap(map);
    }).toList();
  }


  // Delete Favorite
  Future<void> deleteFavorite(int id) async {

    final db = await database;

    await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  // Check Favorite
  Future<bool> isFavorite(int id) async {

    final db = await database;

    final result = await db.query(
      'favorites',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}
