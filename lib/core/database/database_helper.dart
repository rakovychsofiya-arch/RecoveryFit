import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../features/workouts/domain/entities/muscle_taxonomy.dart';
import 'default_exercises_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitness_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onOpen: (db) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS app_settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await _ensureExerciseMuscleColumns(db);
        await _syncDefaultExercises(db);
      },
    );
  }

  Future<void> _ensureExerciseMuscleColumns(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(exercises)');
    final colNames = columns.map((c) => c['name'] as String?).toSet();
    if (!colNames.contains('primary_muscles')) {
      await db.execute(
        "ALTER TABLE exercises ADD COLUMN primary_muscles TEXT NOT NULL DEFAULT '[]'",
      );
    }
    if (!colNames.contains('secondary_muscles')) {
      await db.execute(
        "ALTER TABLE exercises ADD COLUMN secondary_muscles TEXT NOT NULL DEFAULT '[]'",
      );
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Каталог вправ
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        equipment TEXT NOT NULL,
        description TEXT,
        primary_muscles TEXT NOT NULL DEFAULT '[]',
        secondary_muscles TEXT NOT NULL DEFAULT '[]'
      )
    ''');

    // 2. Шаблони тренувань (наприклад: "День ніг", "Спина/Біцепс")
    await db.execute('''
      CREATE TABLE workout_templates (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // 3. Вправи в шаблоні тренування
    await db.execute('''
      CREATE TABLE template_exercises (
        id TEXT PRIMARY KEY,
        template_id TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        equipment TEXT NOT NULL,
        order_index INTEGER NOT NULL,
        default_sets INTEGER NOT NULL,
        default_reps INTEGER NOT NULL,
        default_weight REAL NOT NULL,
        FOREIGN KEY (template_id) REFERENCES workout_templates (id) ON DELETE CASCADE
      )
    ''');

    // 4. Сесії проведених тренувань (силові, кардіо, розтяжка)
    await db.execute('''
      CREATE TABLE workout_sessions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        duration_minutes INTEGER,
        calories_burned INTEGER,
        avg_heart_rate INTEGER,
        distance_km REAL,
        target_muscle_group TEXT,
        rest_timer_duration_seconds INTEGER,
        notes TEXT
      )
    ''');

    // 5. Вправи у конкретному проведеному силовому тренуванні
    await db.execute('''
      CREATE TABLE session_exercises (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        exercise_id TEXT,
        name TEXT NOT NULL,
        equipment TEXT NOT NULL,
        order_index INTEGER NOT NULL,
        notes TEXT,
        FOREIGN KEY (session_id) REFERENCES workout_sessions (id) ON DELETE CASCADE
      )
    ''');

    // 6. Підходи (сети) для конкретної вправи силового тренування
    await db.execute('''
      CREATE TABLE exercise_sets (
        id TEXT PRIMARY KEY,
        session_exercise_id TEXT NOT NULL,
        set_number INTEGER NOT NULL,
        weight REAL NOT NULL,
        reps INTEGER NOT NULL,
        category TEXT NOT NULL,
        rest_time_seconds INTEGER,
        is_completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (session_exercise_id) REFERENCES session_exercises (id) ON DELETE CASCADE
      )
    ''');

    // 7. Метрики здоров'я (кроки, калорії за день)
    await db.execute('''
      CREATE TABLE health_metrics (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL UNIQUE,
        steps_count INTEGER NOT NULL,
        active_calories REAL NOT NULL
      )
    ''');

    // 8. Сесії сну
    await db.execute('''
      CREATE TABLE sleep_sessions (
        id TEXT PRIMARY KEY,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        total_minutes INTEGER NOT NULL,
        deep_minutes INTEGER NOT NULL,
        rem_minutes INTEGER NOT NULL,
        light_minutes INTEGER NOT NULL
      )
    ''');

    // 9. Налаштування додатку (тема тощо)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Початкове наповнення базовими вправами
    await _syncDefaultExercises(db);
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _syncDefaultExercises(Database db) async {
    const uuid = Uuid();
    final existingRows = await db.query(
      'exercises',
      columns: ['id', 'name', 'primary_muscles', 'secondary_muscles'],
    );
    final Map<String, Map<String, dynamic>> existingByNormalized = {};
    for (final row in existingRows) {
      final norm = (row['name'] as String).toLowerCase().replaceAll(' ', '');
      existingByNormalized[norm] = row;
    }

    final batch = db.batch();
    for (final seed in defaultExercisesCatalog) {
      final normalized = seed.name.toLowerCase().replaceAll(' ', '');
      final primaryJson = MuscleTaxonomy.encodeList(seed.primaryMuscles);
      final secondaryJson = MuscleTaxonomy.encodeList(seed.secondaryMuscles);

      final existingRow = existingByNormalized[normalized];
      if (existingRow == null) {
        batch.insert('exercises', {
          'id': uuid.v4(),
          'name': seed.name,
          'category': seed.category,
          'equipment': seed.equipment,
          'description': seed.description,
          'primary_muscles': primaryJson,
          'secondary_muscles': secondaryJson,
        });
        existingByNormalized[normalized] = {'name': seed.name};
      } else {
        final currentPrimary = (existingRow['primary_muscles'] as String?)?.trim() ?? '';
        if (currentPrimary.isEmpty || currentPrimary == '[]') {
          batch.update(
            'exercises',
            {
              'primary_muscles': primaryJson,
              'secondary_muscles': secondaryJson,
            },
            where: 'id = ?',
            whereArgs: [existingRow['id']],
          );
        }
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
