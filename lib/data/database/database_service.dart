import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:trazo/data/database/default_categories.dart';
import 'package:trazo/data/security/database_key_store.dart';

/// Version bumped whenever the schema changes — triggers [onUpgrade].
const _kDbVersion = 1;
const _kDbName = 'trazo.db';

/// Singleton service that owns the connection to the encrypted SQLCipher
/// database.
///
/// ## Security model
/// 1. [DatabaseKeyStore.getOrCreateKey] fetches (or generates) a 256-bit key
///    from the platform secure keystore.
/// 2. The key is passed to SQLCipher as a hex key via [password], which
///    sqflite_sqlcipher forwards through `PRAGMA hexkey`.
/// 3. The raw .db file on disk is AES-256-CBC encrypted; it cannot be opened
///    by standard SQLite tools without the key.
///
/// ## Usage
/// ```dart
/// final db = await DatabaseService.instance.database;
/// ```
class DatabaseService {
  /// Private constructor — use [instance] in production.
  ///
  /// Annotated [visibleForTesting] so test subclasses can call `super.internal()`
  /// without breaking encapsulation in release code.
  @visibleForTesting
  DatabaseService.internal();

  static final DatabaseService instance = DatabaseService.internal();

  Database? _db;

  /// Returns the open, authenticated [Database] connection.
  /// Opens and initialises it on the first call.
  ///
  /// Throws [StateError] if the app is currently locked.
  Future<Database> get database async {
    if (!DatabaseKeyStore.isUnlocked) {
      throw StateError(
        'Database cannot be accessed while the app is locked.',
      );
    }
    _db ??= await _open();
    return _db!;
  }

  /// Closes the database and clears the cached handle.
  /// Call this when the app locks so no SQL can run unauthenticated.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, _kDbName);

    // Retrieve (or create) the encryption key from the secure keystore.
    final key = await DatabaseKeyStore().getOrCreateKey();

    return openDatabase(
      dbPath,
      version: _kDbVersion,
      password: key,           // sqflite_sqlcipher uses PRAGMA hexkey internally
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(_sqlCreateTransactions);
    await db.execute(_sqlCreateBills);
    await db.execute(_sqlCreateCategories);
    await db.execute(_sqlCreateMerchantCategoryMap);
    await db.execute(_sqlCreateSettings);
    await _seedCategories(db);
    await _seedDefaultSettings(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here.
  }

  Future<void> _seedCategories(Database db) async {
    final batch = db.batch();
    for (final cat in kDefaultCategories) {
      batch.insert('categories', cat.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<void> _seedDefaultSettings(Database db) async {
    await db.insert('settings', {
      'auto_lock_minutes': 1,
      'currency': 'PKR',
      'biometric_enabled': 1,
      'reminders_enabled': 1,
    });
  }

  // ── SQL DDL ────────────────────────────────────────────────────────────────

  static const _sqlCreateTransactions = '''
    CREATE TABLE transactions (
      id          INTEGER PRIMARY KEY AUTOINCREMENT,
      amount      REAL    NOT NULL CHECK (amount > 0),
      date        TEXT    NOT NULL,
      merchant    TEXT    NOT NULL,
      category_id INTEGER NOT NULL REFERENCES categories(id),
      reference_id TEXT,
      source_app   TEXT,
      note         TEXT,
      fingerprint  TEXT UNIQUE,
      created_at   TEXT    NOT NULL
    );
  ''';

  static const _sqlCreateBills = '''
    CREATE TABLE bills (
      id                   INTEGER PRIMARY KEY AUTOINCREMENT,
      title                TEXT    NOT NULL,
      payee                TEXT    NOT NULL,
      amount               REAL    NOT NULL CHECK (amount >= 0),
      due_date             TEXT    NOT NULL,
      recurrence           TEXT    NOT NULL DEFAULT 'none',
      status               TEXT    NOT NULL DEFAULT 'pending',
      linked_transaction_id INTEGER REFERENCES transactions(id),
      reminder_enabled     INTEGER NOT NULL DEFAULT 1
    );
  ''';

  static const _sqlCreateCategories = '''
    CREATE TABLE categories (
      id         INTEGER PRIMARY KEY AUTOINCREMENT,
      name       TEXT    NOT NULL UNIQUE,
      icon       INTEGER NOT NULL,
      color      TEXT    NOT NULL,
      is_default INTEGER NOT NULL DEFAULT 0
    );
  ''';

  static const _sqlCreateMerchantCategoryMap = '''
    CREATE TABLE merchant_category_map (
      merchant    TEXT    PRIMARY KEY,
      category_id INTEGER NOT NULL REFERENCES categories(id)
    );
  ''';

  static const _sqlCreateSettings = '''
    CREATE TABLE settings (
      id                INTEGER PRIMARY KEY CHECK (id = 1),
      auto_lock_minutes INTEGER NOT NULL DEFAULT 1,
      currency          TEXT    NOT NULL DEFAULT 'PKR',
      biometric_enabled INTEGER NOT NULL DEFAULT 1,
      reminders_enabled INTEGER NOT NULL DEFAULT 1
    );
  ''';
}
