
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/place.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('nugasyuk.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createReviewsTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        placeId INTEGER NOT NULL,
        placeName TEXT NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE places (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        address TEXT NOT NULL,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        imageUrl TEXT NOT NULL DEFAULT '',
        openingHours TEXT NOT NULL DEFAULT '',
        priceRange TEXT NOT NULL DEFAULT '',
        facilities TEXT NOT NULL DEFAULT '',
        contact TEXT NOT NULL DEFAULT '',
        mapsUrl TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        setting_key TEXT PRIMARY KEY,
        setting_value TEXT NOT NULL
      )
    ''');

    await _createReviewsTable(db);
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE places
        ADD COLUMN isFavorite INTEGER NOT NULL DEFAULT 0
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE app_settings (
          setting_key TEXT PRIMARY KEY,
          setting_value TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE places
        ADD COLUMN imageUrl TEXT NOT NULL DEFAULT ''
      ''');

      await db.execute('''
        ALTER TABLE places
        ADD COLUMN openingHours TEXT NOT NULL DEFAULT ''
      ''');

      await db.execute('''
        ALTER TABLE places
        ADD COLUMN priceRange TEXT NOT NULL DEFAULT ''
      ''');

      await db.execute('''
        ALTER TABLE places
        ADD COLUMN facilities TEXT NOT NULL DEFAULT ''
      ''');

      await db.execute('''
        ALTER TABLE places
        ADD COLUMN contact TEXT NOT NULL DEFAULT ''
      ''');

      await db.execute('''
        ALTER TABLE places
        ADD COLUMN mapsUrl TEXT NOT NULL DEFAULT ''
      ''');
    }

    if (oldVersion < 5) {
      await _createReviewsTable(db);
    }
  }

  // Memasukkan data awal hanya satu kali
  Future<void> seedInitialPlacesIfNeeded() async {
    final db = await database;

    await db.transaction((txn) async {
      final setting = await txn.query(
        'app_settings',
        where: 'setting_key = ?',
        whereArgs: ['initial_places_seeded'],
      );

      if (setting.isNotEmpty) return;

      final places = [
        {
          'name': 'Cozy Coffee Space',
          'location': 'Jambi City',
          'category': 'Cafe',
          'description':
              'Contoh tempat untuk belajar dan mengerjakan tugas dengan suasana nyaman.',
          'address': 'Jambi City',
          'isFavorite': 0,
        },
        {
          'name': 'Quiet Reading Corner',
          'location': 'Jambi City',
          'category': 'Library',
          'description':
              'Contoh tempat membaca dan belajar dengan suasana tenang.',
          'address': 'Jambi City',
          'isFavorite': 0,
        },
        {
          'name': 'Study Corner',
          'location': 'Jambi City',
          'category': 'Coworking',
          'description':
              'Contoh ruang belajar untuk mengerjakan tugas secara mandiri.',
          'address': 'Jambi City',
          'isFavorite': 0,
        },
        {
          'name': 'Ruang Belajar Santai',
          'location': 'Jambi City',
          'category': 'Cafe',
          'description':
              'Contoh tempat berkumpul dan belajar bersama teman.',
          'address': 'Jambi City',
          'isFavorite': 0,
        },
      ];

      for (final place in places) {
        await txn.insert('places', place);
      }

      await txn.insert('app_settings', {
        'setting_key': 'initial_places_seeded',
        'setting_value': 'true',
      });
    });
  }
// Pengaturan aplikasi
Future<String?> getSetting(String key) async {
  final db = await database;

  final result = await db.query(
    'app_settings',
    where: 'setting_key = ?',
    whereArgs: [key],
    limit: 1,
  );

  if (result.isEmpty) return null;

  return result.first['setting_value'] as String;
}

Future<void> saveSetting(String key, String value) async {
  final db = await database;

  await db.insert(
    'app_settings',
    {
      'setting_key': key,
      'setting_value': value,
    },
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}
  // CRUD tempat
  Future<int> insertPlace(Place place) async {
    final db = await database;

    return await db.insert(
      'places',
      place.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Place>> getAllPlaces() async {
    final db = await database;
    final result = await db.query('places');

    return result.map((map) => Place.fromMap(map)).toList();
  }

  Future<int> updatePlace(Place place) async {
    final db = await database;

    return await db.update(
      'places',
      place.toMap(),
      where: 'id = ?',
      whereArgs: [place.id],
    );
  }

  Future<int> deletePlace(int id) async {
    final db = await database;

    return await db.delete(
      'places',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD ulasan
  Future<int> insertReview(Map<String, dynamic> review) async {
    final db = await database;

    return await db.insert('reviews', review);
  }

  Future<List<Map<String, dynamic>>> getAllReviews() async {
    final db = await database;

    return await db.query(
      'reviews',
      orderBy: 'createdAt DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getReviewsByPlace(
    int placeId,
  ) async {
    final db = await database;

    return await db.query(
      'reviews',
      where: 'placeId = ?',
      whereArgs: [placeId],
      orderBy: 'createdAt DESC',
    );
  }

  Future<int> updateReview(
    int id,
    Map<String, dynamic> review,
  ) async {
    final db = await database;

    return await db.update(
      'reviews',
      review,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteReview(int id) async {
    final db = await database;

    return await db.delete(
      'reviews',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
