import 'package:sqflite/sqflite.dart';

import '../models/recording_model.dart';

/// SQLite database service for persisting audio recordings on the device.
class RecordingDbService {
  static final RecordingDbService _instance = RecordingDbService._internal();
  factory RecordingDbService() => _instance;
  RecordingDbService._internal();

  Database? _database;

  /// Get or initialise the database.
  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }

  /// Create the database and the recordings table.
  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = '$dbPath/suara_nabawiy_recordings.db';

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE recordings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            file_path TEXT NOT NULL,
            name TEXT NOT NULL,
            duration_ms INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  /// Insert a new recording and return its ID.
  Future<int> insertRecording(Recording recording) async {
    final db = await database;
    return db.insert('recordings', recording.toMap());
  }

  /// Retrieve all recordings, newest first.
  Future<List<Recording>> getAllRecordings() async {
    final db = await database;
    final maps = await db.query(
      'recordings',
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => Recording.fromMap(m)).toList();
  }

  /// Delete a recording by ID.
  Future<int> deleteRecording(int id) async {
    final db = await database;
    return db.delete('recordings', where: 'id = ?', whereArgs: [id]);
  }
}
