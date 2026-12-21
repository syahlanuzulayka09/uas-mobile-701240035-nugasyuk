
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
          'name': 'Perpustakaan Umum Kota Jambi',
          'location': 'Telanaipura',
          'category': 'Library',
          'description':
              'Perpustakaan umum milik pemerintah Kota Jambi yang menyediakan koleksi bacaan dan ruang baca untuk masyarakat. Cocok untuk membaca, belajar, dan mencari referensi tugas kuliah.',
          'address':
              'Jl. Prof. Dr. Sumantri Brojonegoro, Sungai Putri, Kec. Telanaipura, Kota Jambi, Jambi 36124',
          'isFavorite': 0,
          'imageUrl': 'assets/images/perpus_umum.jpeg',
          'openingHours': 'Senin-Kamis 08.00-15.30, Jumat 08.00-11.00',
          'priceRange': 'Gratis',
          'facilities':
              'Ruang baca umum yang nyaman, Ruang referensi, Ruang E-book/Multimedia, BI Corner, layanan peminjaman buku, dan perpustakaan digital.',
          'contact': '+62-822-5814-0077',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Perpustakaan+Umum+Kota+Jambi',
        },
        {
          'name': 'Nutrihub Jambi',
          'location': 'Beliung, Kota Jambi',
          'category': 'Coworking',
          'description':
              'Ruang kerja bersama dan pusat kolaborasi komunitas yang mendukung kegiatan belajar, diskusi, pertemuan, serta pengembangan ide.',
          'address':
              'Jl. TP. Sriwijaya, Beliung, Kec. Alam Barajo, Kota Jambi, Jambi 36361',
          'isFavorite': 0,
          'imageUrl': 'assets/images/nutrihub.jpeg',
          'openingHours': '08.00-21.00',
          'priceRange': 'Gratis',
          'facilities':
              'Ruang kolaborasi dan kegiatan komunitas, pengembangan ide, ruangan nyaman untuk belajar.',
          'contact': '+62-838-0389-2708',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Nutrihub+Jambi',
        },
        {
          'name': 'MASA',
          'location': 'Simpang III Sipin',
          'category': 'Cafe',
          'description':
              'Cafe dengan suasana nyaman dan interior menarik, cocok untuk bersantai, menikmati kopi, WFH, mengerjakan tugas, dan rapat.',
          'address':
              'Sunan Giri Arizona No.53, Simpang III Sipin, Kota Jambi, Jambi 36126',
          'isFavorite': 0,
          'imageUrl': 'assets/images/masa.jpeg',
          'openingHours': '08.00-23.00',
          'priceRange': '30.000-50.000',
          'facilities':
              'Smoking area indoor ber AC, lantai 2 dilengkapi barbershop, banyak tempat duduk, free refill air putih, WiFi, stopkontak.',
          'contact': '+62-853-8415-8482',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=MASA+a+city+cafe+Jambi',
        },
        {
          'name': 'Kind Comfy Pleasure',
          'location': 'Telanaipura',
          'category': 'Cafe',
          'description':
              'Cafe dengan suasana artistik dan nyaman untuk bersantai. Cocok untuk WFC, berkumpul bersama teman, menikmati kopi dan non-kopi, serta makanan ringan.',
          'address':
              'Jl. Yusuf Singadekane No.134, Sungai Putri, Kec. Telanaipura, Kota Jambi, Jambi 36124',
          'isFavorite': 0,
          'imageUrl': 'assets/images/kind.jpeg',
          'openingHours': '08.00-23.00',
          'priceRange': '15.000-50.000 per orang',
          'facilities':
              'Area outdoor dan indoor, WiFi, smoking area, mushola, photobooth, stopkontak.',
          'contact': '+62-895-2962-3195',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Kind+Comfy+Pleasure+Jambi',
        },
        {
          'name': 'Kissa CommonPlace',
          'location': 'Telanaipura, Kota Jambi',
          'category': 'Cafe',
          'description':
              'Cafe dengan suasana artistik dan nyaman. Cocok untuk bersantai, berkumpul, maupun mengerjakan tugas. Tersedia pilihan makanan dan minuman.',
          'address':
              'Jl. Raja Yamin No.26, Telanaipura, Kec. Telanaipura, Kota Jambi, Jambi 36129',
          'isFavorite': 0,
          'imageUrl': 'assets/images/kissa_commonplace.jpeg',
          'openingHours': '08.00-23.00',
          'priceRange': 'Rp. 25.000-50.000 per orang',
          'facilities':
              'Area outdoor dan indoor, meeting room, smoking room, WiFi, stopkontak, ruang VIP, musholla, area parkir luas.',
          'contact': '+62-858-7668-2656',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Kissa+CommonPlace+Jambi',
        },
        {
          'name': 'Selatan Coffe',
          'location': 'Pasir Putih',
          'category': 'Cafe',
          'description':
              'Coffee shop bernuansa industrial dengan area indoor dan outdoor. Menyediakan kopi, makanan, dan menu mie. Cocok untuk bersantai, berkumpul, maupun mengerjakan tugas.',
          'address':
              'Jl. Layang-layang No.37a, Pasir Putih, Kec. Jambi Selatan, Kota Jambi, Jambi 36129',
          'isFavorite': 0,
          'imageUrl': 'assets/images/Selatan.jpeg',
          'openingHours': '08.00-22.00',
          'priceRange': '25.000-50.000',
          'facilities':
              'Area indoor dan outdoor cukup luas, area parkir luas, WiFi, stopkontak.',
          'contact': '+62-896-1933-4343',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Selatan+Coffee+Jambi',
        },
        {
          'name': 'Berteduh Backyard & Beverages',
          'location': 'Jl. Hibah Ibrahim',
          'category': 'Cafe',
          'description':
              'Cafe bernuansa alam dengan pepohonan asri dan rindang, kolam ikan, serta suasana tenang. Cocok untuk bersantai dan mengerjakan tugas.',
          'address':
              'Jl. Hibah Ibrahim Lorong Budaya, Kel. Rawasari, Kec. Alam Barajo, Jambi, Jambi 36125',
          'isFavorite': 0,
          'imageUrl': 'assets/images/berteduh.jpeg',
          'openingHours': '09.00-22.00',
          'priceRange': '20.000-50.000',
          'facilities':
              'Area indoor dan outdoor luas, area parkir, pemandangan tenang, games seperti Uno, WiFi, stopkontak.',
          'contact': '+62-812-7417-4426',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Berteduh+Backyard+Jambi',
        },
        {
          'name': 'Perpustakaan Wilayah Provinsi Jambi',
          'location': 'Simpang IV Sipin, Telanaipura',
          'category': 'Library',
          'description':
              'Perpustakaan tingkat provinsi yang menyediakan sumber bacaan dan referensi, termasuk koleksi sejarah, budaya, dan informasi daerah Jambi. Cocok untuk belajar dan mencari referensi.',
          'address':
              'Jl. Rd Poerboyo Kolopaking, Simpang IV Sipin, Kec. Telanaipura, Kota Jambi, Jambi 36361',
          'isFavorite': 0,
          'imageUrl': 'assets/images/perpus_wilayah.jpeg',
          'openingHours': 'Senin-Kamis 07.30-16.00, Jumat 07.30-11.45',
          'priceRange': 'Gratis',
          'facilities':
              'Layanan perpustakaan umum dan koleksi referensi daerah, ruang belajar dan membaca nyaman ber-AC, banyak pilihan buku.',
          'contact': '0741-61310',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Perpustakaan+Wilayah+Provinsi+Jambi',
        },
        {
          'name': 'Coworking Space Rumah BUMN Jambi',
          'location': 'Jelutung',
          'category': 'Coworking',
          'description':
              'Ruang kerja bersama yang dapat dimanfaatkan untuk belajar, berdiskusi, meeting, workshop, dan kegiatan komunitas.',
          'address':
              'Jl. Nuri 1 No. 16, RT.23, Kel. Jelutung, Kota Jambi, Jambi 36124',
          'isFavorite': 0,
          'imageUrl': 'assets/images/rumah_bumn.jpeg',
          'openingHours': '08.00-16.00',
          'priceRange':
              'Gratis untuk kegiatan tertentu sesuai ketentuan dan pemesanan pengelola',
          'facilities':
              'Ruang meeting, ruang kolaborasi, kopi dan camilan produk UMKM.',
          'contact': '+62-812-6238-7318',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Rumah+BUMN+Jambi',
        },
        {
          'name': 'CW Coffe & Eatery',
          'location': 'Jelutung',
          'category': 'Cafe',
          'description':
              'CW Coffee & Eatery merupakan coffee shop dan tempat nongkrong di kawasan Jelutung, Kota Jambi. Cocok untuk mengerjakan tugas, belajar, berdiskusi, maupun berkumpul bersama teman. Dengan jam operasional 24 jam, pengunjung dapat datang kapan saja.',
          'address':
              'Jl. Hayam Wuruk No.46, Jelutung, Kec. Jelutung, Kota Jambi, Jambi 36136',
          'isFavorite': 0,
          'imageUrl': 'assets/images/cwcoffe.jpeg',
          'openingHours': '24 Jam',
          'priceRange': '25.000-50.000',
          'facilities':
              'Area indoor dan outdoor luas, WiFi, mushola, tersedia mesin print.',
          'contact': '+62-812-9635-5286',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=CW+Coffee+Eatery+Jambi',
        },
        {
          'name': 'Madilog',
          'location': 'Kawasan JBC',
          'category': 'Cafe',
          'description':
              'Madilog merupakan coffee shop di kawasan Jambi Business Center (JBC), Kota Jambi. Cocok untuk mengerjakan tugas, berdiskusi, atau menghabiskan waktu bersama teman. Dengan jam operasional 24 jam, Madilog dapat menjadi pilihan untuk beraktivitas pada malam hari.',
          'address':
              'Jl. Kolonel Abunjani, Kompleks JBC, Kec. Telanaipura, Kota Jambi, Jambi 36361',
          'isFavorite': 0,
          'imageUrl': 'assets/images/madilog.jpeg',
          'openingHours': '24 Jam',
          'priceRange': '25.000-60.000',
          'facilities':
              'Area indoor dan outdoor, WiFi, pilihan menu kopi dan makanan beragam.',
          'contact': '+62-813-6717-9702',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Madilog+JBC+Jambi',
        },
        {
          'name': 'Kopi Kenangan Ruko Unja',
          'location': 'Ruko Unja Mendalo',
          'category': 'Cafe',
          'description':
              'Kopi Kenangan Ruko UNJA merupakan coffee shop di kawasan Mendalo Darat, dekat Universitas Jambi. Lokasinya strategis bagi mahasiswa untuk menikmati kopi atau minuman lainnya, singgah, bersantai, dan berkumpul bersama teman.',
          'address':
              'Kawasan Ruko UNJA, Mendalo Darat, Kec. Jambi Luar Kota, Kabupaten Muaro Jambi, Jambi 36361',
          'isFavorite': 0,
          'imageUrl': 'assets/images/kopken.jpeg',
          'openingHours': '24 Jam',
          'priceRange': '10.000-35.000',
          'facilities':
              'Area pembelian kopi atau minuman, tempat duduk, WiFi.',
          'contact': '+62-813-5825-3645',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Kopi+Kenangan+Ruko+UNJA+Mendalo',
        },
        {
          'name': 'Cafe Simpang Kopi Mendalo',
          'location': 'Mendalo Darat',
          'category': 'Cafe',
          'description':
              'Cafe Simpang Kopi Mendalo merupakan tempat nongkrong di kawasan Mendalo Darat, Kabupaten Muaro Jambi. Dapat menjadi pilihan mahasiswa untuk bersantai, menikmati kopi, berdiskusi, maupun mengerjakan tugas bersama teman.',
          'address':
              'Mendalo Darat Jambi, Kec. Jambi Luar Kota, Kabupaten Muaro Jambi',
          'isFavorite': 0,
          'imageUrl': 'assets/images/simpangkopi.jpeg',
          'openingHours': '08.00-23.00',
          'priceRange': '25.000-50.000',
          'facilities':
              'Area nongkrong, area berkumpul bersama teman, pilihan tempat menikmati kopi dan makanan.',
          'contact': '+62-812-7447-6396',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=Cafe+Simpang+Kopi+Mendalo',
        },
        {
          'name': 'Tomoro Coffe-UNJA Mendalo',
          'location': 'Mendalo Darat',
          'category': 'Cafe',
          'description':
              'TOMORO COFFEE Universitas Jambi merupakan coffee shop modern yang berlokasi dekat lingkungan kampus Universitas Jambi di Mendalo. Cocok untuk singgah, menikmati kopi, berdiskusi, dan mengerjakan tugas.',
          'address':
              'Jl. Jambi-MA Bulian, Mendalo Darat, Kec. Jambi Luar Kota, Kabupaten Muaro Jambi',
          'isFavorite': 0,
          'imageUrl': 'assets/images/tomoro.jpeg',
          'openingHours': '08.00-00.00',
          'priceRange': '25.000-50.000',
          'facilities':
              'Layanan takeaway, WiFi, area singgah sebelum atau sesudah kuliah, area nongkrong.',
          'contact': '+62-811-7878-7807',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=TOMORO+COFFEE+Universitas+Jambi+Mendalo',
        },
        {
          'name': "NEED'S YOU",
          'location': 'Kawasan Danau Sipin',
          'category': 'Cafe',
          'description':
              'NEED’S YOU merupakan cafe dan tempat makan di kawasan Danau Solok Sipin Kota Jambi yang memiliki area indoor dan outdoor dengan suasana nyaman serta pemandangan Danau Sipin. Cocok untuk nongkrong, mengerjakan tugas, dan berkumpul bersama teman dan keluarga.',
          'address':
              'Jl. Slamet Riyadi, Solok Sipin, Kec. Telanaipura, Kota Jambi, Jambi 36124',
          'isFavorite': 0,
          'imageUrl': 'assets/images/needsyou.jpeg',
          'openingHours': '09.00-00.00',
          'priceRange': '25.000-50.000',
          'facilities':
              'Area indoor dan outdoor, pemandangan Danau Sipin, WiFi.',
          'contact': '+62-852-6969-9449',
          'mapsUrl':
              'https://www.google.com/maps/search/?api=1&query=NEEDS+YOU+Cafe+Jambi',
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
