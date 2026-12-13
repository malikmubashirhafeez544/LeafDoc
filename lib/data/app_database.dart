import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/scan_model.dart';

/// SQLite layer. Screen widgets must access data through ScanStore.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;

    final basePath = await getDatabasesPath();
    final dbPath = p.join(basePath, 'leafdoc.db');

    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scans (
            id TEXT PRIMARY KEY,
            crop TEXT NOT NULL,
            disease TEXT NOT NULL,
            confidence INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            advice TEXT NOT NULL DEFAULT '',
            image_path TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_scans_created_at ON scans(created_at)',
        );
        await db.execute(
          'CREATE INDEX idx_scans_crop ON scans(crop)',
        );
        await db.execute(
          'CREATE INDEX idx_scans_disease ON scans(disease)',
        );
      },
    );

    return _db!;
  }

  Future<List<Scan>> getAllScans() async {
    final db = await database;
    final rows = await db.query('scans', orderBy: 'created_at DESC');
    return rows.map(Scan.fromMap).toList();
  }

  Future<Scan?> getScanById(String id) async {
    final db = await database;
    final rows = await db.query(
      'scans',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Scan.fromMap(rows.first);
  }

  Future<void> insertScan(Scan scan) async {
    final db = await database;
    await db.insert(
      'scans',
      scan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateScan(Scan scan) async {
    final db = await database;
    await db.update(
      'scans',
      scan.toMap(),
      where: 'id = ?',
      whereArgs: [scan.id],
    );
  }

  Future<void> deleteScan(String id) async {
    final db = await database;
    await db.delete('scans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllScans() async {
    final db = await database;
    await db.delete('scans');
  }

  Future<int> countScans() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM scans',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
