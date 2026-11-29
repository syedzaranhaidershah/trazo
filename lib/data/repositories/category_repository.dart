import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/domain/models/category.dart';

/// CRUD operations for the [Category] table.
class CategoryRepository {
  const CategoryRepository(this._db);

  final DatabaseService _db;

  Future<int> insert(Category category) async {
    final db = await _db.database;
    return db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<Category?> getById(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Category.fromMap(rows.first);
  }

  Future<Category?> getByName(String name) async {
    final db = await _db.database;
    final rows = await db.query(
      'categories',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    return rows.isEmpty ? null : Category.fromMap(rows.first);
  }

  Future<List<Category>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> update(Category category) async {
    assert(category.id != null, 'Cannot update a category without an id');
    final db = await _db.database;
    return db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  /// Deletes a non-default category. Throws [StateError] if attempted on a
  /// default category.
  Future<int> delete(int id) async {
    final db = await _db.database;
    final rows = await db.query(
      'categories',
      columns: ['is_default'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    if ((rows.first['is_default'] as int) == 1) {
      throw StateError('Default categories cannot be deleted.');
    }
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
