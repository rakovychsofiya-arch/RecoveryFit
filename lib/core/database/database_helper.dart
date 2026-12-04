import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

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
        await _syncDefaultExercises(db);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Каталог вправ
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        equipment TEXT NOT NULL,
        description TEXT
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

  static final List<Map<String, String>> defaultExercises = [
    // 1. Низ: Сідниці, біцепс стегна, квадрицепс, привідні
    {
      'name': 'Присідання зі штангою',
      'category': 'Ноги',
      'equipment': 'barbell',
      'desc': 'Базова багатосуглобова вправа: задіюються квадрицепси, сідниці та м\'язи-стабілізатори кору',
    },
    {
      'name': 'Присідання в тренажері Сміта / Гак',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Базова вправа з фіксованою траєкторією: дозволяє акцентувати навантаження на квадрицепси та сідниці без осьового тиску',
    },
    {
      'name': 'Присідання з гантеллю (Пліє / Кубкові)',
      'category': 'Ноги',
      'equipment': 'dumbbells',
      'desc': 'Глибокий присід з гантеллю: задіюються сідничні м\'язи, квадрицепси та внутрішня поверхня стегна',
    },
    {
      'name': 'Присід до п\'ят',
      'category': 'Ноги',
      'equipment': 'bodyweight',
      'desc': 'Варіація присідань з акцентом на ізоляцію квадрицепса та розтягування біцепса стегна',
    },
    {
      'name': 'Сідничний міст зі штангою',
      'category': 'Ноги',
      'equipment': 'barbell',
      'desc': 'Базова вправа: максимальна ізоляція та пікове навантаження на великий сідничний м\'яз',
    },
    {
      'name': 'Сідничний міст у тренажері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольоване опрацювання сідниць у спеціальному тренажері з плавним опором',
    },
    {
      'name': 'Румунська тяга зі штангою',
      'category': 'Ноги',
      'equipment': 'barbell',
      'desc': 'Базова вправа: потужне розтягування та навантаження задньої поверхні стегна і сідниць',
    },
    {
      'name': 'Румунська тяга з гантелями',
      'category': 'Ноги',
      'equipment': 'dumbbells',
      'desc': 'Комфортна варіація румунської тяги: задіюються біцепс стегна та сідниці з природною траєкторією кистей',
    },
    {
      'name': 'Румунська тяга на одній нозі',
      'category': 'Ноги',
      'equipment': 'dumbbells',
      'desc': 'Однонога тяга з гантеллю: глибоке опрацювання сідниць, біцепса стегна та покращення балансу',
    },
    {
      'name': 'Згинання ніг у тренажері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольована вправа: прицільне навантаження на двоголовий м\'яз стегна (біцепс стегна)',
    },
    {
      'name': 'Розгинання ніг у тренажері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольована вправа: опрацювання чотириголового м\'яза стегна (квадрицепса)',
    },
    {
      'name': 'Розведення ніг у тренажері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольована вправа для середніх та малих сідничних м\'язів, формує круглу форму сідниць',
    },
    {
      'name': 'Зведення ніг у тренажері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольоване навантаження на привідні м\'язи внутрішньої частини стегна',
    },
    {
      'name': 'Жим ногами в тренажері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Базова багатосуглобова вправа: розвиток квадрицепсів, біцепсів стегна та сідниць без перевантаження спини',
    },
    {
      'name': 'Випади з гантелями',
      'category': 'Ноги',
      'equipment': 'dumbbells',
      'desc': 'Багатосуглобова вправа: задіюються сідниці, квадрицепси та м\'язи-стабілізатори тазу',
    },
    {
      'name': 'Відведення ноги назад у кросовері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольована вправа в кросовері з нижнього блоку: пікове скорочення великого сідничного м\'яза',
    },
    {
      'name': 'Відведення ноги в сторону в кросовері',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізоляція середнього сідничного м\'яза для формування округлості та верхньої лінії стегна',
    },
    {
      'name': 'Гіперекстензія',
      'category': 'Ноги',
      'equipment': 'bodyweight',
      'desc': 'Базова вправа: зміцнення поперекових розгиначів спини, сідниць та підколінних сухожиль',
    },
    {
      'name': 'Підйом на ікри',
      'category': 'Ноги',
      'equipment': 'machine',
      'desc': 'Ізольоване навантаження на литкові та камбалоподібні м\'язи гомілки',
    },

    // 2. Верх: Спина та дельти (плечі)
    {
      'name': 'Підтягування на турніку',
      'category': 'Спина',
      'equipment': 'bodyweight',
      'desc': 'Базова багатосуглобова вправа: задіюються найширші м\'язи спини, круглі м\'язи, плечі та біцепс',
    },
    {
      'name': 'Тяга верхнього блоку до грудей',
      'category': 'Спина',
      'equipment': 'machine',
      'desc': 'Базова вправа на тренажері: задіюються широкі м\'язи спини, плечі та біцепс, розширює силует спини',
    },
    {
      'name': 'Тяга нижнього блоку до пояса',
      'category': 'Спина',
      'equipment': 'machine',
      'desc': 'Базова горизонтальна тяга: опрацьовує товщину спини, найширші, ромбоподібні м\'язи та задню дельту',
    },
    {
      'name': 'Тяга гантелі однією рукою в нахилі',
      'category': 'Спина',
      'equipment': 'dumbbells',
      'desc': 'Базова одностороння тяга: глибока амплітуда для найширших м\'язів спини та трапецій',
    },
    {
      'name': 'Пуловер у кросовері на спину',
      'category': 'Спина',
      'equipment': 'machine',
      'desc': 'Ізольована тяга прямими руками: розтягування та пікове скорочення найширших м\'язів спини',
    },
    {
      'name': 'Тяга штанги в нахилі',
      'category': 'Спина',
      'equipment': 'barbell',
      'desc': 'Базова багатосуглобова вправа для формування маси та товщини м\'язів спини',
    },
    {
      'name': 'Махи гантелями в сторони',
      'category': 'Плечі',
      'equipment': 'dumbbells',
      'desc': 'Ізольована вправа для середньої дельти: візуально розширює плечі та створює спортивний силует',
    },
    {
      'name': 'Махи гантелями перед собою',
      'category': 'Плечі',
      'equipment': 'dumbbells',
      'desc': 'Ізольована вправа для переднього пучка дельтоподібного м\'яза',
    },
    {
      'name': 'Жим гантелей вгору сидячи',
      'category': 'Плечі',
      'equipment': 'dumbbells',
      'desc': 'Базова вправа над головою: комплексний розвиток передніх і середніх дельт та трицепса',
    },
    {
      'name': 'Армійський жим стоячи',
      'category': 'Плечі',
      'equipment': 'barbell',
      'desc': 'Класичний базовий жим над головою для сили та об\'єму дельт і верхнього плечового пояса',
    },
    {
      'name': 'Зворотний метелик (задня дельта)',
      'category': 'Плечі',
      'equipment': 'machine',
      'desc': 'Ізольована вправа у тренажері для заднього пучка дельт і ромбоподібних м\'язів',
    },
    {
      'name': 'Тяга канату до лоба (Face Pull)',
      'category': 'Плечі',
      'equipment': 'machine',
      'desc': 'Вправа в кросовері: опрацьовує задню дельту, ротатори плеча та покращує поставу',
    },

    // 3. Груди, руки (біцепс, трицепс) та Кор
    {
      'name': 'Жим штанги лежачи',
      'category': 'Груди',
      'equipment': 'barbell',
      'desc': 'Базова вправа: задіюються великі грудні м\'язи, передні дельти та трицепс',
    },
    {
      'name': 'Жим гантелей лежачи',
      'category': 'Груди',
      'equipment': 'dumbbells',
      'desc': 'Базова вправа з гантелями: дозволяє глибше опустити вагу для максимального розтягування грудних',
    },
    {
      'name': 'Жим гантелей на похилій лаві',
      'category': 'Груди',
      'equipment': 'dumbbells',
      'desc': 'Базова вправа під кутом: акцент на верхню частину грудних м\'язів та передню дельту',
    },
    {
      'name': 'Метелик на груди (Pec-Deck)',
      'category': 'Груди',
      'equipment': 'machine',
      'desc': 'Ізольоване зведення рук у тренажері: акцентоване навантаження та пампінг грудних м\'язів',
    },
    {
      'name': 'Віджимання від підлоги',
      'category': 'Груди',
      'equipment': 'bodyweight',
      'desc': 'Класична багатосуглобова вправа для грудей, передніх дельт, трицепсів та стабілізації тіла',
    },
    {
      'name': 'Згинання рук зі штангою на біцепс',
      'category': 'Руки',
      'equipment': 'barbell',
      'desc': 'Базова вправа: максимальне навантаження на двоголовий м\'яз плеча (біцепс)',
    },
    {
      'name': 'Згинання рук з гантелями на біцепс',
      'category': 'Руки',
      'equipment': 'dumbbells',
      'desc': 'Ізольована вправа з супінацією кисті для розвитку піку біцепса',
    },
    {
      'name': 'Молотки з гантелями (Hammer Curls)',
      'category': 'Руки',
      'equipment': 'dumbbells',
      'desc': 'Вправа нейтральним хватом: задіюються плечопроменевий м\'яз (брахіаліс), біцепс та передпліччя',
    },
    {
      'name': 'Розгинання рук на трицепс у кросовері',
      'category': 'Руки',
      'equipment': 'machine',
      'desc': 'Ізольоване розгинання рук на блоці: прицільне навантаження на латеральну та медіальну голівки трицепса',
    },
    {
      'name': 'Французький жим з гантеллю з-за голови',
      'category': 'Руки',
      'equipment': 'dumbbells',
      'desc': 'Ізоляція трицепса: максимальне розтягування довгої голівки трицепса',
    },
    {
      'name': 'Французький жим зі штангою',
      'category': 'Руки',
      'equipment': 'barbell',
      'desc': 'Класична вправа для формування маси та об\'єму трицепса',
    },
    {
      'name': 'Зворотні віджимання від лавки',
      'category': 'Руки',
      'equipment': 'bodyweight',
      'desc': 'Базова вправа з власною вагою на трицепс, передню дельту та груди',
    },
    {
      'name': 'Скручування на прес',
      'category': 'Кор',
      'equipment': 'bodyweight',
      'desc': 'Класична вправа для прямих м\'язів живота та формування плоского преса',
    },
    {
      'name': 'Планка на ліктях',
      'category': 'Кор',
      'equipment': 'bodyweight',
      'desc': 'Статична стабілізація всього кору, глибоких м\'язів преса та попереку',
    },
  ];

  Future<void> _syncDefaultExercises(Database db) async {
    const uuid = Uuid();
    final existing = await db.query('exercises', columns: ['name']);
    final existingNames = existing
        .map((e) => (e['name'] as String).toLowerCase().replaceAll(' ', ''))
        .toSet();

    final batch = db.batch();
    for (var ex in defaultExercises) {
      final normalized = ex['name']!.toLowerCase().replaceAll(' ', '');
      if (!existingNames.contains(normalized)) {
        batch.insert('exercises', {
          'id': uuid.v4(),
          'name': ex['name'],
          'category': ex['category'],
          'equipment': ex['equipment'],
          'description': ex['desc'],
        });
        existingNames.add(normalized);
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
