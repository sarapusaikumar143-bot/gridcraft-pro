import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/collage_models.dart';

class DraftDatabase {
  DraftDatabase._();
  static final DraftDatabase instance = DraftDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'gridcraft_drafts.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE drafts (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            updatedAt INTEGER NOT NULL,
            photoCount INTEGER NOT NULL,
            layoutId TEXT NOT NULL,
            aspectRatioId TEXT NOT NULL,
            outerMargin REAL NOT NULL,
            innerSpacing REAL NOT NULL,
            cornerRadius REAL NOT NULL,
            backgroundColorValue INTEGER NOT NULL,
            slotsJson TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<CollageDraft>> getAllDrafts() async {
    final db = await database;
    final rows = await db.query('drafts', orderBy: 'updatedAt DESC');
    return rows.map(CollageDraft.fromMap).toList();
  }

  Future<void> saveDraft(CollageDraft draft) async {
    final db = await database;
    await db.insert(
      'drafts',
      draft.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteDraft(String id) async {
    final db = await database;
    await db.delete('drafts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('drafts');
  }
}
