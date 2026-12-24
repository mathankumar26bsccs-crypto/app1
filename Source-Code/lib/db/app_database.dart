import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../models/pet_food_product.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import 'repository.dart';

class SqliteRepository implements AppRepository {
  SqliteRepository._(this._db);
  final Database _db;

  static Future<SqliteRepository> open() async {
    final dbPath = await getDatabasesPath();
    final fullPath = '$dbPath/petfood_scanner.db';
    final db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pets (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            species TEXT NOT NULL,
            life_stage TEXT NOT NULL,
            age_months INTEGER,
            weight_kg REAL,
            owner_sensitivities TEXT NOT NULL DEFAULT '',
            notes TEXT NOT NULL DEFAULT '',
            is_active INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE products (
            id TEXT PRIMARY KEY,
            brand TEXT NOT NULL DEFAULT '',
            name TEXT NOT NULL DEFAULT '',
            species TEXT,
            product_type TEXT NOT NULL DEFAULT 'unknown',
            life_stages TEXT NOT NULL DEFAULT '',
            adequacy_statement TEXT NOT NULL DEFAULT '',
            crude_protein REAL,
            moisture REAL,
            crude_fat REAL,
            crude_fiber REAL,
            weight_grams REAL,
            price REAL,
            currency_symbol TEXT NOT NULL DEFAULT '₹',
            ingredients TEXT NOT NULL DEFAULT '',
            raw_label_text TEXT NOT NULL DEFAULT '',
            source TEXT NOT NULL DEFAULT 'manual',
            ocr_available INTEGER NOT NULL DEFAULT 0,
            image_path TEXT,
            associated_pet_id TEXT,
            notes TEXT NOT NULL DEFAULT '',
            is_saved INTEGER NOT NULL DEFAULT 1,
            scanned_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE scan_records (
            id TEXT PRIMARY KEY,
            product_id TEXT NOT NULL,
            pet_id TEXT,
            scanned_at TEXT NOT NULL,
            source TEXT NOT NULL,
            ocr_available INTEGER NOT NULL DEFAULT 0,
            image_path TEXT,
            raw_label_text TEXT NOT NULL DEFAULT ''
          )
        ''');
      },
    );
    return SqliteRepository._(db);
  }

  @override
  Future<List<PetProfile>> getPets() async {
    final rows = await _db.query('pets', orderBy: 'created_at ASC');
    return rows.map(PetProfile.fromMap).toList();
  }

  @override
  Future<void> upsertPet(PetProfile pet) async {
    await _db.insert(
      'pets',
      pet.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> setActivePet(String petId) async {
    await _db.transaction((txn) async {
      await txn.update('pets', {'is_active': 0});
      await txn.update(
        'pets',
        {'is_active': 1, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [petId],
      );
    });
  }

  @override
  Future<void> deletePet(String petId) async {
    await _db.delete('pets', where: 'id = ?', whereArgs: [petId]);
  }

  @override
  Future<List<PetFoodProduct>> getProducts() async {
    final rows = await _db.query('products', orderBy: 'scanned_at DESC');
    return rows.map(PetFoodProduct.fromMap).toList();
  }

  @override
  Future<void> upsertProduct(PetFoodProduct product) async {
    await _db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _db.transaction((txn) async {
      await txn.delete('products', where: 'id = ?', whereArgs: [productId]);
      await txn.delete(
        'scan_records',
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    });
  }

  @override
  Future<void> clearAllProducts() async {
    await _db.transaction((txn) async {
      await txn.delete('products');
      await txn.delete('scan_records');
    });
  }

  @override
  Future<List<ScanRecord>> getScanRecords({String? productId}) async {
    final rows = productId == null
        ? await _db.query('scan_records', orderBy: 'scanned_at DESC')
        : await _db.query(
            'scan_records',
            where: 'product_id = ?',
            whereArgs: [productId],
            orderBy: 'scanned_at DESC',
          );
    return rows.map(ScanRecord.fromMap).toList();
  }

  @override
  Future<void> addScanRecord(ScanRecord record) async {
    await _db.insert(
      'scan_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clearAllData() async {
    await _db.transaction((txn) async {
      await txn.delete('pets');
      await txn.delete('products');
      await txn.delete('scan_records');
    });
  }
}

/// Safe in-memory repository used on web preview or as a graceful fallback if
/// SQLite fails to initialize.
class InMemoryRepository implements AppRepository {
  final List<PetProfile> _pets = [];
  final List<PetFoodProduct> _products = [];
  final List<ScanRecord> _records = [];

  @override
  Future<List<PetProfile>> getPets() async => List.unmodifiable(_pets);

  @override
  Future<void> upsertPet(PetProfile pet) async {
    final idx = _pets.indexWhere((p) => p.id == pet.id);
    if (idx >= 0) {
      _pets[idx] = pet;
    } else {
      _pets.add(pet);
    }
  }

  @override
  Future<void> setActivePet(String petId) async {
    for (var i = 0; i < _pets.length; i++) {
      _pets[i] = _pets[i].copyWith(isActive: _pets[i].id == petId);
    }
  }

  @override
  Future<void> deletePet(String petId) async {
    _pets.removeWhere((p) => p.id == petId);
  }

  @override
  Future<List<PetFoodProduct>> getProducts() async {
    final copy = [..._products]
      ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return copy;
  }

  @override
  Future<void> upsertProduct(PetFoodProduct product) async {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      _products[idx] = product;
    } else {
      _products.add(product);
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
    _records.removeWhere((r) => r.productId == productId);
  }

  @override
  Future<void> clearAllProducts() async {
    _products.clear();
    _records.clear();
  }

  @override
  Future<List<ScanRecord>> getScanRecords({String? productId}) async {
    if (productId == null) return List.unmodifiable(_records);
    return _records.where((r) => r.productId == productId).toList();
  }

  @override
  Future<void> addScanRecord(ScanRecord record) async {
    _records.insert(0, record);
  }

  @override
  Future<void> clearAllData() async {
    _pets.clear();
    _products.clear();
    _records.clear();
  }
}

Future<AppRepository> openAppRepository() async {
  if (kIsWeb) return InMemoryRepository();
  try {
    return await SqliteRepository.open();
  } catch (e) {
    debugPrint('SQLite init failed, falling back to in-memory store: $e');
    return InMemoryRepository();
  }
}
