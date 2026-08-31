import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/location_entry.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('locus.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE location_entries (
        id TEXT PRIMARY KEY,
        startTimestamp TEXT NOT NULL,
        endTimestamp TEXT,
        latitude REAL,
        longitude REAL,
        city TEXT NOT NULL,
        country TEXT NOT NULL,
        source TEXT NOT NULL,
        notes TEXT
      )
    ''');
  }

  Future<void> insertEntry(LocationEntry entry) async {
    final db = await database;
    await db.insert(
      'location_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<LocationEntry>> getEntriesInRange(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.query(
      'location_entries',
      where: 'startTimestamp >= ? AND startTimestamp <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'startTimestamp ASC',
    );
    return result.map((map) => LocationEntry.fromMap(map)).toList();
  }

  Future<List<LocationEntry>> getAllEntries() async {
    final db = await database;
    final result = await db.query('location_entries', orderBy: 'startTimestamp ASC');
    return result.map((map) => LocationEntry.fromMap(map)).toList();
  }

  Future<void> updateEntry(LocationEntry entry) async {
    final db = await database;
    await db.update(
      'location_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteEntry(String id) async {
    final db = await database;
    await db.delete('location_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}