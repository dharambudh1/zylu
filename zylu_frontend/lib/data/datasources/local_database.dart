import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

/// Opens and migrates the local offline-first SQLite database.
class LocalDatabase {
  LocalDatabase._(this._db);

  final Database _db;
  Database get db => _db;

  static Future<LocalDatabase> open({String? overridePath}) async {
    final path =
        overridePath ??
        p.join(await getDatabasesPath(), AppConstants.dbFileName);
    final db = await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) async {
        await _createSchema(database);
      },
    );
    return LocalDatabase._(db);
  }

  static Future<LocalDatabase> openFromFactory(
    DatabaseFactory factory,
    String path,
  ) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: AppConstants.dbVersion,
        onCreate: (database, version) async => _createSchema(database),
      ),
    );
    return LocalDatabase._(db);
  }

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE employees_cache (
        id TEXT PRIMARY KEY,
        employee_code TEXT NOT NULL,
        photo_url TEXT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone_number TEXT,
        designation TEXT NOT NULL,
        department TEXT NOT NULL,
        total_experience_months INTEGER NOT NULL,
        relevant_experience_months INTEGER NOT NULL,
        joining_date TEXT NOT NULL,
        resignation_date TEXT,
        relieving_date TEXT,
        employment_status TEXT NOT NULL,
        employment_type TEXT NOT NULL,
        work_location TEXT,
        work_mode TEXT,
        notes TEXT,
        client_updated_at TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        sync_status TEXT NOT NULL DEFAULT 'synced',
        pending_operation TEXT NOT NULL DEFAULT 'none',
        retry_count INTEGER NOT NULL DEFAULT 0,
        next_retry_at TEXT,
        last_error TEXT,
        validation_errors TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_emp_status_join ON employees_cache(employment_status, joining_date, deleted_at)',
    );
    await db.execute(
      'CREATE INDEX idx_emp_sync ON employees_cache(sync_status)',
    );
    await db.execute(
      'CREATE TABLE sync_meta (key TEXT PRIMARY KEY, value TEXT)',
    );
  }

  Future<void> close() => _db.close();
}
