import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';
import '../security/pin_service.dart';

/// SQLCipher-encrypted local database for offline service directory caching
/// and optional trusted contacts. Never stores referral codes or chat logs.
class EncryptedDatabase {
  static const _dbName = 'enatsafe_vault.db';
  static const _dbKeyStorageKey = 'enatsafe_sqlcipher_key';

  final SecureKeyValueStore _secureStore;
  Database? _db;

  EncryptedDatabase({SecureKeyValueStore? secureStore})
      : _secureStore = secureStore ?? FlutterSecureKeyValueStore();

  Future<Database?> get database async {
    if (kIsWeb) return null; // SQLCipher is mobile-only; web uses memory.
    if (_db != null && _db!.isOpen) return _db;

    var key = await _secureStore.read(_dbKeyStorageKey);
    if (key == null) {
      final rng = Random.secure();
      final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
      key = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await _secureStore.write(_dbKeyStorageKey, key);
    }

    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);

    _db = await openDatabase(
      dbPath,
      password: key,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cached_services (
            id TEXT PRIMARY KEY,
            payload TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE trusted_contacts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL
          )
        ''');
      },
    );
    return _db;
  }

  Future<void> cacheServices(List<Map<String, dynamic>> services) async {
    final db = await database;
    if (db == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    batch.delete('cached_services');
    for (final s in services) {
      batch.insert(
        'cached_services',
        {
          'id': s['id'].toString(),
          'payload': jsonEncode(s),
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedServices() async {
    final db = await database;
    if (db == null) return [];
    final rows = await db.query('cached_services');
    return rows
        .map((r) => jsonDecode(r['payload'] as String) as Map<String, dynamic>)
        .toList();
  }

  Future<void> saveTrustedContact(String id, String name, String phone) async {
    final db = await database;
    if (db == null) return;
    await db.insert(
      'trusted_contacts',
      {'id': id, 'name': name, 'phone': phone},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, String>>> getTrustedContacts() async {
    final db = await database;
    if (db == null) return [];
    final rows = await db.query('trusted_contacts');
    return rows
        .map((r) => {
              'id': r['id'] as String,
              'name': r['name'] as String,
              'phone': r['phone'] as String,
            })
        .toList();
  }

  /// Wipes the encrypted database and removes all keys from secure storage.
  Future<void> deleteEverything() async {
    if (!kIsWeb) {
      if (_db != null && _db!.isOpen) {
        await _db!.close();
      }
      _db = null;
      final dbDir = await getDatabasesPath();
      final dbPath = p.join(dbDir, _dbName);
      await deleteDatabase(dbPath);
    }
    await _secureStore.deleteAll();
  }
}
