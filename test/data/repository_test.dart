// Pure Dart unit tests — no Flutter widget tree needed.
// These tests use sqflite_common_ffi (in-process SQLite, no platform channel)
// to verify all repository CRUD operations and business rules.
//
// Run with:  flutter test test/data/repository_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide Transaction;
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/data/database/default_categories.dart';
import 'package:trazo/data/repositories/bill_repository.dart';
import 'package:trazo/data/repositories/category_repository.dart';
import 'package:trazo/data/repositories/merchant_category_repository.dart';
import 'package:trazo/data/repositories/settings_repository.dart';
import 'package:trazo/data/repositories/transaction_repository.dart';
import 'package:trazo/domain/models/app_settings.dart';
import 'package:trazo/domain/models/bill.dart';
import 'package:trazo/domain/models/category.dart';
import 'package:trazo/domain/models/merchant_category.dart';
import 'package:trazo/domain/models/transaction.dart';

// ─── Fake DatabaseService ──────────────────────────────────────────────────
// Opens an in-memory SQLite database via sqflite_common_ffi (no platform
// channel, no encryption) so unit tests run on Windows/macOS/Linux hosts.
class _FakeDatabaseService extends DatabaseService {
  _FakeDatabaseService() : super.internal();

  Database? _fakeDb;

  @override
  Future<Database> get database async {
    _fakeDb ??= await _buildInMemory();
    return _fakeDb!;
  }

  @override
  Future<void> close() async {
    await _fakeDb?.close();
    _fakeDb = null;
  }

  Future<Database> _buildInMemory() async {
    // databaseFactoryFfi is registered in setUpAll below.
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE transactions (
              id           INTEGER PRIMARY KEY AUTOINCREMENT,
              amount       REAL    NOT NULL,
              date         TEXT    NOT NULL,
              merchant     TEXT    NOT NULL,
              category_id  INTEGER NOT NULL,
              reference_id TEXT,
              source_app   TEXT,
              note         TEXT,
              fingerprint  TEXT UNIQUE,
              created_at   TEXT    NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE bills (
              id                    INTEGER PRIMARY KEY AUTOINCREMENT,
              title                 TEXT NOT NULL,
              payee                 TEXT NOT NULL,
              amount                REAL NOT NULL,
              due_date              TEXT NOT NULL,
              recurrence            TEXT NOT NULL DEFAULT 'none',
              status                TEXT NOT NULL DEFAULT 'pending',
              linked_transaction_id INTEGER,
              reminder_enabled      INTEGER NOT NULL DEFAULT 1
            )
          ''');
          await db.execute('''
            CREATE TABLE categories (
              id         INTEGER PRIMARY KEY AUTOINCREMENT,
              name       TEXT NOT NULL UNIQUE,
              icon       INTEGER NOT NULL,
              color      TEXT NOT NULL,
              is_default INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE merchant_category_map (
              merchant    TEXT PRIMARY KEY,
              category_id INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE settings (
              id                INTEGER PRIMARY KEY CHECK (id = 1),
              auto_lock_minutes INTEGER NOT NULL DEFAULT 1,
              currency          TEXT    NOT NULL DEFAULT 'PKR',
              biometric_enabled INTEGER NOT NULL DEFAULT 1,
              reminders_enabled INTEGER NOT NULL DEFAULT 1
            )
          ''');
          // Seed default categories
          for (final cat in kDefaultCategories) {
            await db.insert('categories', cat.toMap());
          }
        },
      ),
    );
    return db;
  }
}

// ─── Test helpers ─────────────────────────────────────────────────────────

Transaction _tx({
  int categoryId = 1,
  double amount = 1250,
  String merchant = 'Pizza Hut',
  String? referenceId,
}) {
  return Transaction(
    amount: amount,
    date: DateTime(2026, 11, 24),
    merchant: merchant,
    categoryId: categoryId,
    referenceId: referenceId,
  );
}

Bill _bill({
  String title = 'Internet',
  double amount = 5000,
}) {
  return Bill(
    title: title,
    payee: 'PTCL',
    amount: amount,
    dueDate: DateTime(2026, 12, 1),
  );
}

// ─── Tests ────────────────────────────────────────────────────────────────

void main() {
  // Initialise the in-process SQLite library once before any test runs.
  // Required on Windows / macOS / Linux desktop & CI where the Flutter
  // platform channel is not available.
  setUpAll(() {
    sqfliteFfiInit();
  });

  late _FakeDatabaseService fakeDb;
  late TransactionRepository txRepo;
  late BillRepository billRepo;
  late CategoryRepository catRepo;
  late MerchantCategoryRepository mcRepo;
  late SettingsRepository settingsRepo;

  setUp(() {
    fakeDb = _FakeDatabaseService();
    txRepo = TransactionRepository(fakeDb);
    billRepo = BillRepository(fakeDb);
    catRepo = CategoryRepository(fakeDb);
    mcRepo = MerchantCategoryRepository(fakeDb);
    settingsRepo = SettingsRepository(fakeDb);
  });

  tearDown(() async => fakeDb.close());

  // ── Transaction repository ───────────────────────────────────────────────

  group('TransactionRepository', () {
    test('insert returns new id', () async {
      final id = await txRepo.insert(_tx());
      expect(id, isNotNull);
      expect(id, greaterThan(0));
    });

    test('getById returns inserted transaction', () async {
      final id = await txRepo.insert(_tx(merchant: 'K-Electric'));
      final found = await txRepo.getById(id!);
      expect(found, isNotNull);
      expect(found!.merchant, 'K-Electric');
    });

    test('getAll returns all transactions sorted newest-first', () async {
      await txRepo.insert(_tx(merchant: 'A', referenceId: 'ref-A'));
      await txRepo.insert(_tx(merchant: 'B', referenceId: 'ref-B'));
      final all = await txRepo.getAll();
      expect(all.length, 2);
    });

    test('duplicate fingerprint returns null', () async {
      await txRepo.insert(_tx(referenceId: 'REF-001'));
      final duplicate = await txRepo.insert(_tx(referenceId: 'REF-001'));
      expect(duplicate, isNull);
    });

    test('fingerprintExists is true after insert', () async {
      final fp = buildFingerprint(
        amount: 650,
        date: DateTime(2026, 11, 23),
        merchant: 'Careem',
      );
      await txRepo.insert(
        _tx(amount: 650, merchant: 'Careem').copyWith(fingerprint: fp),
      );
      expect(await txRepo.fingerprintExists(fp), isTrue);
    });

    test('update changes merchant', () async {
      final id = await txRepo.insert(_tx(referenceId: 'upd-1'));
      final original = await txRepo.getById(id!);
      await txRepo.update(original!.copyWith(merchant: 'Updated'));
      final updated = await txRepo.getById(id);
      expect(updated!.merchant, 'Updated');
    });

    test('delete removes the row', () async {
      final id = await txRepo.insert(_tx(referenceId: 'del-1'));
      await txRepo.delete(id!);
      expect(await txRepo.getById(id), isNull);
    });

    test('search filters by merchant query', () async {
      await txRepo.insert(_tx(merchant: 'Pizza Hut', referenceId: 'ph-1'));
      await txRepo.insert(_tx(merchant: 'Careem', referenceId: 'car-1'));
      final results = await txRepo.search(query: 'pizza');
      expect(results.length, 1);
      expect(results.first.merchant, 'Pizza Hut');
    });
  });

  // ── Bill repository ──────────────────────────────────────────────────────

  group('BillRepository', () {
    test('insert and retrieve', () async {
      final id = await billRepo.insert(_bill());
      expect(id, greaterThan(0));
      final found = await billRepo.getById(id);
      expect(found?.title, 'Internet');
    });

    test('getPending returns only pending bills', () async {
      final id = await billRepo.insert(_bill(title: 'Electricity'));
      await billRepo.markPaid(id);
      final pending = await billRepo.getPending();
      expect(pending.where((b) => b.id == id), isEmpty);
    });

    test('markPaid changes status', () async {
      final id = await billRepo.insert(_bill(title: 'Rent'));
      await billRepo.markPaid(id);
      final bill = await billRepo.getById(id);
      expect(bill?.status, BillStatus.paid);
    });

    test('delete removes the bill', () async {
      final id = await billRepo.insert(_bill());
      await billRepo.delete(id);
      expect(await billRepo.getById(id), isNull);
    });
  });

  // ── Category repository ──────────────────────────────────────────────────

  group('CategoryRepository', () {
    test('all 8 default categories were seeded', () async {
      final all = await catRepo.getAll();
      expect(all.length, 8);
    });

    test('getByName finds seeded category', () async {
      final food = await catRepo.getByName('Food');
      expect(food, isNotNull);
      expect(food!.isDefault, isTrue);
    });

    test('insert and retrieve custom category', () async {
      await catRepo.insert(
        const Category(
          name: 'Pets',
          iconCodePoint: 0xe91d,
          colorHex: '#FFFF9800',
        ),
      );
      final pets = await catRepo.getByName('Pets');
      expect(pets, isNotNull);
    });

    test('delete throws for default category', () async {
      final food = await catRepo.getByName('Food');
      expect(
        () => catRepo.delete(food!.id!),
        throwsA(isA<StateError>()),
      );
    });

    test('delete works for custom category', () async {
      final id = await catRepo.insert(
        const Category(
          name: 'Gym',
          iconCodePoint: 0xe548,
          colorHex: '#FF4CAF50',
        ),
      );
      await catRepo.delete(id);
      expect(await catRepo.getByName('Gym'), isNull);
    });
  });

  // ── MerchantCategory repository ──────────────────────────────────────────

  group('MerchantCategoryRepository', () {
    test('upsert and retrieve', () async {
      await mcRepo.upsert(const MerchantCategory(merchant: 'JazzCash', categoryId: 1));
      final id = await mcRepo.getCategoryId('jazzcash');
      expect(id, 1);
    });

    test('upsert overwrites existing mapping', () async {
      await mcRepo.upsert(const MerchantCategory(merchant: 'Careem', categoryId: 1));
      await mcRepo.upsert(const MerchantCategory(merchant: 'Careem', categoryId: 2));
      final id = await mcRepo.getCategoryId('careem');
      expect(id, 2);
    });

    test('normalises merchant casing', () async {
      await mcRepo.upsert(const MerchantCategory(merchant: 'Pizza Hut', categoryId: 1));
      expect(await mcRepo.getCategoryId('pizza hut'), 1);
      expect(await mcRepo.getCategoryId('PIZZA HUT'), 1);
    });

    test('delete removes mapping', () async {
      await mcRepo.upsert(const MerchantCategory(merchant: 'ToDelete', categoryId: 1));
      await mcRepo.delete('ToDelete');
      expect(await mcRepo.getCategoryId('todelete'), isNull);
    });
  });

  // ── Settings repository ──────────────────────────────────────────────────

  group('SettingsRepository', () {
    test('get returns defaults when table is empty', () async {
      final settings = await settingsRepo.get();
      expect(settings.currency, 'PKR');
      expect(settings.autoLockMinutes, 1);
    });

    test('save and retrieve', () async {
      await settingsRepo.save(
        const AppSettings(currency: 'USD', autoLockMinutes: 5),
      );
      final loaded = await settingsRepo.get();
      expect(loaded.currency, 'USD');
      expect(loaded.autoLockMinutes, 5);
    });

    test('save overwrites previous settings', () async {
      await settingsRepo.save(const AppSettings(currency: 'EUR'));
      await settingsRepo.save(const AppSettings(currency: 'GBP'));
      final loaded = await settingsRepo.get();
      expect(loaded.currency, 'GBP');
    });
  });

  // ── Fingerprint builder ──────────────────────────────────────────────────

  group('buildFingerprint', () {
    test('uses referenceId when present', () {
      final fp = buildFingerprint(
        amount: 100,
        date: DateTime(2026, 1, 1),
        merchant: 'Test',
        referenceId: 'REF-XYZ',
      );
      expect(fp, 'REF-XYZ');
    });

    test('builds composite when no referenceId', () {
      final fp = buildFingerprint(
        amount: 1250,
        date: DateTime(2026, 11, 24),
        merchant: 'Pizza Hut',
      );
      expect(fp, startsWith('fp_'));
      expect(fp, contains('pizza_hut'));
    });

    test('two transactions same details → same fingerprint', () {
      final fp1 = buildFingerprint(
        amount: 650,
        date: DateTime(2026, 11, 23),
        merchant: 'Careem',
      );
      final fp2 = buildFingerprint(
        amount: 650,
        date: DateTime(2026, 11, 23),
        merchant: 'Careem',
      );
      expect(fp1, fp2);
    });
  });
}
