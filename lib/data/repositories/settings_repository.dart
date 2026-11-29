import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/domain/models/app_settings.dart';

/// Reads and writes the single-row [AppSettings] record.
class SettingsRepository {
  const SettingsRepository(this._db);

  final DatabaseService _db;

  Future<AppSettings> get() async {
    final db = await _db.database;
    final rows = await db.query('settings', limit: 1);
    if (rows.isEmpty) {
      await _insertDefaults(db);
      return const AppSettings();
    }
    return AppSettings.fromMap(rows.first);
  }

  Future<void> save(AppSettings settings) async {
    final db = await _db.database;
    await db.insert(
      'settings',
      {'id': 1, ...settings.toMap()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _insertDefaults(Database db) async {
    await db.insert('settings', {'id': 1, ...const AppSettings().toMap()});
  }
}
