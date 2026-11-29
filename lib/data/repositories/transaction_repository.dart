import 'package:sqflite_sqlcipher/sqflite.dart' hide Transaction;
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/domain/models/transaction.dart';

/// Builds a stable fingerprint for duplicate detection.
///
/// Rule (PROJECT_CONTEXT.md §9):
/// - If [referenceId] is non-empty → fingerprint = referenceId.
/// - Otherwise → composite of amount + date (day) + normalised merchant.
String buildFingerprint({
  required double amount,
  required DateTime date,
  required String merchant,
  String? referenceId,
}) {
  if (referenceId != null && referenceId.trim().isNotEmpty) {
    return referenceId.trim();
  }
  final norm = merchant.toLowerCase().replaceAll(RegExp(r'\s+'), '_');
  final day =
      '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  return 'fp_${amount.toStringAsFixed(0)}_${day}_$norm';
}

/// CRUD operations for the [Transaction] table.
class TransactionRepository {
  const TransactionRepository(this._db);

  final DatabaseService _db;

  // ── Create ──────────────────────────────────────────────────────────────────

  /// Inserts [tx], auto-computing the fingerprint if absent.
  ///
  /// Returns the new row id, or `null` if the fingerprint already exists
  /// (i.e. a duplicate was detected).
  Future<int?> insert(Transaction tx) async {
    final db = await _db.database;
    final fp = tx.fingerprint ??
        buildFingerprint(
          amount: tx.amount,
          date: tx.date,
          merchant: tx.merchant,
          referenceId: tx.referenceId,
        );
    final row = tx.copyWith(fingerprint: fp);
    try {
      return await db.insert(
        'transactions',
        row.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return null;
      rethrow;
    }
  }

  // ── Read ────────────────────────────────────────────────────────────────────

  Future<Transaction?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Transaction.fromMap(rows.first);
  }

  Future<List<Transaction>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('transactions', orderBy: 'date DESC');
    return rows.map(Transaction.fromMap).toList();
  }

  Future<List<Transaction>> search({
    int? categoryId,
    DateTime? from,
    DateTime? to,
    String? query,
  }) async {
    final db = await _db.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (categoryId != null) {
      conditions.add('category_id = ?');
      args.add(categoryId);
    }
    if (from != null) {
      conditions.add('date >= ?');
      args.add(from.toIso8601String());
    }
    if (to != null) {
      conditions.add('date <= ?');
      args.add(to.toIso8601String());
    }
    if (query != null && query.isNotEmpty) {
      conditions.add('(merchant LIKE ? OR note LIKE ?)');
      args
        ..add('%$query%')
        ..add('%$query%');
    }

    final where = conditions.isEmpty ? null : conditions.join(' AND ');
    final rows = await db.query(
      'transactions',
      where: where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return rows.map(Transaction.fromMap).toList();
  }

  Future<bool> fingerprintExists(String fingerprint) async {
    final db = await _db.database;
    final rows = await db.query(
      'transactions',
      columns: ['id'],
      where: 'fingerprint = ?',
      whereArgs: [fingerprint],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // ── Update ──────────────────────────────────────────────────────────────────

  Future<int> update(Transaction tx) async {
    assert(tx.id != null, 'Cannot update a transaction without an id');
    final db = await _db.database;
    return db.update(
      'transactions',
      tx.toMap(),
      where: 'id = ?',
      whereArgs: [tx.id],
    );
  }

  // ── Delete ──────────────────────────────────────────────────────────────────

  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    final db = await _db.database;
    await db.delete('transactions');
  }
}
