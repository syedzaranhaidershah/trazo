import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/domain/models/bill.dart';

/// CRUD operations for the [Bill] table.
class BillRepository {
  const BillRepository(this._db);

  final DatabaseService _db;

  // ── Create ─────────────────────────────────────────────────────────────────

  Future<int> insert(Bill bill) async {
    final db = await _db.database;
    return db.insert('bills', bill.toMap());
  }

  // ── Read ───────────────────────────────────────────────────────────────────

  Future<Bill?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'bills',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Bill.fromMap(rows.first);
  }

  Future<List<Bill>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('bills', orderBy: 'due_date ASC');
    return rows.map(Bill.fromMap).toList();
  }

  /// Returns all bills with [BillStatus.pending] ordered by due date.
  Future<List<Bill>> getPending() async {
    final db = await _db.database;
    final rows = await db.query(
      'bills',
      where: 'status = ?',
      whereArgs: ['pending'],
      orderBy: 'due_date ASC',
    );
    return rows.map(Bill.fromMap).toList();
  }

  // ── Update ─────────────────────────────────────────────────────────────────

  Future<int> update(Bill bill) async {
    assert(bill.id != null, 'Cannot update a bill without an id');
    final db = await _db.database;
    return db.update(
      'bills',
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }

  /// Marks a bill as paid and optionally links it to [transactionId].
  Future<int> markPaid(int billId, {int? transactionId}) async {
    final db = await _db.database;
    return db.update(
      'bills',
      {
        'status': BillStatus.paid.name,
        'linked_transaction_id': transactionId,
      },
      where: 'id = ?',
      whereArgs: [billId],
    );
  }

  // ── Delete ─────────────────────────────────────────────────────────────────

  Future<int> delete(int id) async {
    final db = await _db.database;
    return db.delete('bills', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    final db = await _db.database;
    await db.delete('bills');
  }
}
