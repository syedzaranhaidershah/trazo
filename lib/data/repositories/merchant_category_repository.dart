import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/domain/models/merchant_category.dart';

/// Stores and looks up user-corrected merchant → category mappings.
class MerchantCategoryRepository {
  const MerchantCategoryRepository(this._db);

  final DatabaseService _db;

  /// Normalises [merchant] to a consistent lookup key.
  String _normalise(String merchant) =>
      merchant.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Saves or overwrites the category for [merchant].
  Future<void> upsert(MerchantCategory mapping) async {
    final db = await _db.database;
    await db.insert(
      'merchant_category_map',
      {'merchant': _normalise(mapping.merchant), 'category_id': mapping.categoryId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Returns the learned [categoryId] for [merchant], or null if unknown.
  Future<int?> getCategoryId(String merchant) async {
    final db = await _db.database;
    final rows = await db.query(
      'merchant_category_map',
      columns: ['category_id'],
      where: 'merchant = ?',
      whereArgs: [_normalise(merchant)],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['category_id'] as int;
  }

  Future<List<MerchantCategory>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('merchant_category_map');
    return rows.map(MerchantCategory.fromMap).toList();
  }

  Future<void> delete(String merchant) async {
    final db = await _db.database;
    await db.delete(
      'merchant_category_map',
      where: 'merchant = ?',
      whereArgs: [_normalise(merchant)],
    );
  }
}
