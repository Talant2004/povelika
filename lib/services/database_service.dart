import 'dart:async';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/thermal_data.dart';
import '../models/verification_record.dart';
import '../models/treatment_plan.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Кэш для хранения данных при восстановлении БД
  List<ThermalData> _dataCache = [];

  /// Очищает и пересоздает базу данных
  Future<void> clearDatabase({bool clearCache = true}) async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
        print('Старый экземпляр базы данных закрыт');
      }

      // Очищаем кэш только если явно запрошено
      if (clearCache) {
        _dataCache.clear();
        print('Кэш очищен');
      } else {
        print('Кэш сохранен: ${_dataCache.length} записей');
      }

      // Используем тот же путь, что и в _initDatabase
      final directory = await getApplicationDocumentsDirectory();
      String path = join(directory.path, 'povelika.db');
      print('Удаляем старую базу данных: $path');

      // Удаляем файл базы данных
      final file = File(path);
      if (await file.exists()) {
        try {
          await file.delete();
          print('Старая база данных удалена');
        } catch (e) {
          print('Ошибка удаления файла базы данных: $e');
        }
      }

      // Пересоздаем базу данных
      _database = await _initDatabase();
      print('База данных пересоздана');
    } catch (e) {
      print('Ошибка очистки базы данных: $e');
      rethrow;
    }
  }

  /// Восстанавливает базу данных с сохранением данных
  Future<void> _recoverDatabase() async {
    try {
      print('Начинаем восстановление базы данных...');
      print('Используем кэш с ${_dataCache.length} записями');

      // Закрываем старую базу
      if (_database != null) {
        await _database!.close();
        _database = null;
        print('Старый экземпляр базы данных закрыт');
      }

      // Удаляем файл базы данных
      final directory = await getApplicationDocumentsDirectory();
      String path = join(directory.path, 'povelika.db');
      final file = File(path);
      if (await file.exists()) {
        try {
          await file.delete();
          print('Старая база данных удалена');
        } catch (e) {
          print('Ошибка удаления файла базы данных: $e');
        }
      }

      // Пересоздаем базу данных
      _database = await _initDatabase();
      print('База данных пересоздана');

      // Восстанавливаем данные из кэша
      if (_dataCache.isNotEmpty) {
        print('Восстанавливаем ${_dataCache.length} записей из кэша...');
        for (final data in _dataCache) {
          try {
            await _database!.insert('thermal_data', data.toDatabaseJson());
          } catch (e) {
            print('Ошибка восстановления записи ${data.id}: $e');
          }
        }
        print('Восстановлено ${_dataCache.length} записей из кэша');
      } else {
        print('Кэш пуст, восстанавливать нечего');
      }
    } catch (e) {
      print('Ошибка восстановления базы данных: $e');
      rethrow;
    }
  }

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      try {
        // Простая проверка доступности базы данных
        await _database!.rawQuery('SELECT 1');
        return _database!;
      } catch (e) {
        print('База данных недоступна, пересоздаем: $e');
        await _database!.close();
        _database = null;
      }
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      // Используем path_provider для получения правильного пути
      final directory = await getApplicationDocumentsDirectory();
      String path = join(directory.path, 'povelika.db');
      print('Инициализация базы данных по пути: $path');

      // Убеждаемся, что директория существует
      final dir = Directory(directory.path);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
        print('Создана директория: ${directory.path}');
      }

      final database = await openDatabase(
        path,
        version: 3,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        readOnly: false, // Явно указываем, что база не только для чтения
      );

      print('База данных успешно инициализирована');
      return database;
    } catch (e) {
      print('Ошибка инициализации базы данных: $e');
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Thermal data table
    await db.execute('''
      CREATE TABLE thermal_data (
        id TEXT PRIMARY KEY,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        temperature REAL NOT NULL,
        temperatureDifference REAL,
        ndvi REAL,
        timestamp TEXT NOT NULL,
        imagePath TEXT NOT NULL,
        rjpegPath TEXT,
        zone TEXT NOT NULL,
        verificationStatus TEXT NOT NULL,
        notes TEXT,
        photoPaths TEXT,
        x INTEGER,
        y INTEGER,
        width INTEGER,
        height INTEGER
      )
    ''');

    // Verification records table
    await db.execute('''
      CREATE TABLE verification_records (
        id TEXT PRIMARY KEY,
        thermal_data_id TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        ground_temperature REAL NOT NULL,
        ground_photo_path TEXT,
        notes TEXT,
        result TEXT NOT NULL,
        additional_photo_paths TEXT,
        operator_name TEXT,
        gps_accuracy REAL,
        FOREIGN KEY (thermal_data_id) REFERENCES thermal_data (id)
      )
    ''');

    // Treatment plans table
    await db.execute('''
      CREATE TABLE treatment_plans (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        scheduled_date INTEGER,
        status TEXT NOT NULL,
        notes TEXT,
        operator_name TEXT
      )
    ''');

    // Treatment zones table
    await db.execute('''
      CREATE TABLE treatment_zones (
        id TEXT PRIMARY KEY,
        treatment_plan_id TEXT NOT NULL,
        name TEXT NOT NULL,
        coordinates TEXT NOT NULL,
        treatment_type TEXT NOT NULL,
        dosage REAL NOT NULL,
        dosage_unit TEXT NOT NULL,
        product_name TEXT,
        notes TEXT,
        priority TEXT NOT NULL,
        area REAL NOT NULL,
        FOREIGN KEY (treatment_plan_id) REFERENCES treatment_plans (id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Миграция с версии 1 на 2: обновляем названия столбцов
      await db.execute('ALTER TABLE thermal_data RENAME TO thermal_data_old');

      // Создаем новую таблицу с правильными названиями столбцов
      await db.execute('''
        CREATE TABLE thermal_data (
          id TEXT PRIMARY KEY,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          temperature REAL NOT NULL,
          ndvi REAL,
          timestamp TEXT NOT NULL,
          imagePath TEXT NOT NULL,
          rjpegPath TEXT,
          zone TEXT NOT NULL,
          verificationStatus TEXT NOT NULL,
          notes TEXT,
          photoPaths TEXT
        )
      ''');

      // Копируем данные из старой таблицы
      await db.execute('''
        INSERT INTO thermal_data 
        SELECT id, latitude, longitude, temperature, ndvi, 
               datetime(timestamp, 'unixepoch') as timestamp,
               image_path as imagePath, rjpeg_path as rjpegPath,
               zone, verification_status as verificationStatus,
               notes, photo_paths as photoPaths
        FROM thermal_data_old
      ''');

      // Удаляем старую таблицу
      await db.execute('DROP TABLE thermal_data_old');
    }

    if (oldVersion < 3) {
      // Миграция с версии 2 на 3: пересоздаем таблицу с новыми полями
      await db.execute('DROP TABLE IF EXISTS thermal_data');
      await db.execute('''
        CREATE TABLE thermal_data (
          id TEXT PRIMARY KEY,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          temperature REAL NOT NULL,
          temperatureDifference REAL,
          ndvi REAL,
          timestamp TEXT NOT NULL,
          imagePath TEXT NOT NULL,
          rjpegPath TEXT,
          zone TEXT NOT NULL,
          verificationStatus TEXT NOT NULL,
          notes TEXT,
          photoPaths TEXT,
          x INTEGER,
          y INTEGER,
          width INTEGER,
          height INTEGER
        )
      ''');
    }
  }

  // Thermal Data CRUD operations
  Future<String> insertThermalData(ThermalData data) async {
    try {
      print('Вставляем данные в базу: ${data.id}');
      final db = await database;

      // Проверяем, существует ли уже запись с таким ID
      final existingData = await db.query(
        'thermal_data',
        where: 'id = ?',
        whereArgs: [data.id],
      );

      if (existingData.isNotEmpty) {
        print('Запись с ID ${data.id} уже существует, пропускаем вставку');
        return data.id;
      }

      print('База данных получена, вставляем запись...');
      await db.insert('thermal_data', data.toDatabaseJson());
      print('Запись успешно вставлена: ${data.id}');

      // Сохраняем в кэш для возможного восстановления (только если еще нет)
      if (!_dataCache.any((cached) => cached.id == data.id)) {
        _dataCache.add(data);
      }

      return data.id;
    } catch (e) {
      print('Ошибка вставки данных ${data.id}: $e');

      // Если база данных недоступна, просто сохраняем в кэш (только если еще нет)
      print('Сохраняем данные в кэш: ${data.id}');
      if (!_dataCache.any((cached) => cached.id == data.id)) {
        _dataCache.add(data);
      }
      return data.id;
    }
  }

  Future<List<ThermalData>> getAllThermalData() async {
    try {
      print('Получаем все тепловые данные...');
      final db = await database;
      print('База данных получена, выполняем запрос...');

      final List<Map<String, dynamic>> maps = await db.query('thermal_data');
      print('Получено ${maps.length} записей из базы данных');

      final result = List.generate(
        maps.length,
        (i) => ThermalData.fromDatabaseJson(maps[i]),
      );

      print('Данные успешно загружены: ${result.length} записей');

      // Проверяем на дублирование по ID
      final uniqueResults = <String, ThermalData>{};
      for (final data in result) {
        if (uniqueResults.containsKey(data.id)) {
          print('⚠️ Найдено дублирование по ID: ${data.id}');
        } else {
          uniqueResults[data.id] = data;
        }
      }

      final finalResult = uniqueResults.values.toList();
      if (finalResult.length != result.length) {
        print(
          '⚠️ Удалено ${result.length - finalResult.length} дублированных записей',
        );
      }

      // Обновляем кэш
      _dataCache = finalResult;

      return finalResult;
    } catch (e) {
      print('Ошибка получения всех тепловых данных: $e');

      // Если ошибка "read-only", попробуем пересоздать базу
      if (e.toString().contains('read-only')) {
        print('База данных в режиме только для чтения, пересоздаем...');
        try {
          // Сохраняем данные из кэша перед очисткой
          final cachedData = List<ThermalData>.from(_dataCache);
          print('Сохраняем ${cachedData.length} записей из кэша');

          await clearDatabase(clearCache: false);

          // Восстанавливаем данные в новую базу
          for (final data in cachedData) {
            await insertThermalData(data);
          }

          // Попробуем еще раз
          final db = await database;
          final List<Map<String, dynamic>> maps = await db.query(
            'thermal_data',
          );
          final result = List.generate(
            maps.length,
            (i) => ThermalData.fromDatabaseJson(maps[i]),
          );
          _dataCache = result;
          print('Восстановлено ${result.length} записей в новую базу');
          return result;
        } catch (e2) {
          print('Ошибка после пересоздания базы: $e2');
        }
      }

      // Если база данных недоступна, возвращаем данные из кэша
      if (_dataCache.isNotEmpty) {
        print(
          'База данных недоступна, возвращаем ${_dataCache.length} записей из кэша',
        );
        return _dataCache;
      }

      // Если кэш пуст, возвращаем пустой список
      print('Кэш пуст, возвращаем пустой список');
      return [];
    }
  }

  Future<ThermalData?> getThermalDataById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'thermal_data',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ThermalData.fromDatabaseJson(maps.first);
    }
    return null;
  }

  Future<List<ThermalData>> getThermalDataByZone(TemperatureZone zone) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'thermal_data',
      where: 'zone = ?',
      whereArgs: [zone.name],
    );
    return List.generate(
      maps.length,
      (i) => ThermalData.fromDatabaseJson(maps[i]),
    );
  }

  Future<int> updateThermalData(ThermalData data) async {
    try {
      print('Обновляем тепловые данные: ${data.id}');
      final db = await database;
      print('База данных получена, обновляем запись...');

      final result = await db.update(
        'thermal_data',
        data.toDatabaseJson(),
        where: 'id = ?',
        whereArgs: [data.id],
      );

      print('Тепловые данные успешно обновлены: ${data.id}');
      return result;
    } catch (e) {
      print('Ошибка обновления тепловых данных ${data.id}: $e');

      // Если ошибка связана с режимом только для чтения, пересоздаем базу
      if (e.toString().contains('read only') ||
          e.toString().contains('readonly') ||
          e.toString().contains('Unsupported operation: read-only')) {
        print(
          'Обнаружена ошибка "read only" при обновлении данных, восстанавливаем базу данных...',
        );
        await _recoverDatabase();

        // Повторяем попытку обновления
        final db = await database;
        final result = await db.update(
          'thermal_data',
          data.toDatabaseJson(),
          where: 'id = ?',
          whereArgs: [data.id],
        );
        print(
          'Тепловые данные успешно обновлены после пересоздания БД: ${data.id}',
        );
        return result;
      }

      rethrow;
    }
  }

  Future<int> deleteThermalData(String id) async {
    final db = await database;
    return await db.delete('thermal_data', where: 'id = ?', whereArgs: [id]);
  }

  // Verification Records CRUD operations
  Future<String> insertVerificationRecord(VerificationRecord record) async {
    try {
      print('Вставляем запись верификации: ${record.id}');
      final db = await database;
      print('База данных получена, вставляем запись верификации...');
      await db.insert('verification_records', record.toJson());
      print('Запись верификации успешно вставлена: ${record.id}');
      return record.id;
    } catch (e) {
      print('Ошибка вставки записи верификации ${record.id}: $e');

      // Если ошибка связана с режимом только для чтения, пересоздаем базу
      if (e.toString().contains('read only') ||
          e.toString().contains('readonly') ||
          e.toString().contains('Unsupported operation: read-only')) {
        print(
          'Обнаружена ошибка "read only" при вставке записи верификации, восстанавливаем базу данных...',
        );
        await _recoverDatabase();

        // Повторяем попытку вставки
        final db = await database;
        await db.insert('verification_records', record.toJson());
        print(
          'Запись верификации успешно вставлена после пересоздания БД: ${record.id}',
        );
        return record.id;
      }

      rethrow;
    }
  }

  Future<List<VerificationRecord>> getVerificationRecordsByThermalDataId(
    String thermalDataId,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'verification_records',
      where: 'thermal_data_id = ?',
      whereArgs: [thermalDataId],
    );
    return List.generate(
      maps.length,
      (i) => VerificationRecord.fromJson(maps[i]),
    );
  }

  // Treatment Plans CRUD operations
  Future<String> insertTreatmentPlan(TreatmentPlan plan) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('treatment_plans', plan.toJson());
      for (final zone in plan.zones) {
        await txn.insert('treatment_zones', {
          ...zone.toJson(),
          'treatment_plan_id': plan.id,
        });
      }
    });
    return plan.id;
  }

  Future<List<TreatmentPlan>> getAllTreatmentPlans() async {
    final db = await database;
    final List<Map<String, dynamic>> planMaps = await db.query(
      'treatment_plans',
    );

    List<TreatmentPlan> plans = [];
    for (final planMap in planMaps) {
      final plan = TreatmentPlan.fromJson(planMap);
      final zones = await getTreatmentZonesByPlanId(plan.id);
      plans.add(plan.copyWith(zones: zones));
    }
    return plans;
  }

  Future<List<TreatmentZone>> getTreatmentZonesByPlanId(String planId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'treatment_zones',
      where: 'treatment_plan_id = ?',
      whereArgs: [planId],
    );
    return List.generate(maps.length, (i) => TreatmentZone.fromJson(maps[i]));
  }

  Future<int> updateTreatmentPlan(TreatmentPlan plan) async {
    final db = await database;
    return await db.transaction((txn) async {
      // Update plan
      final result = await txn.update(
        'treatment_plans',
        plan.toJson(),
        where: 'id = ?',
        whereArgs: [plan.id],
      );

      // Delete old zones
      await txn.delete(
        'treatment_zones',
        where: 'treatment_plan_id = ?',
        whereArgs: [plan.id],
      );

      // Insert new zones
      for (final zone in plan.zones) {
        await txn.insert('treatment_zones', {
          ...zone.toJson(),
          'treatment_plan_id': plan.id,
        });
      }

      return result;
    });
  }

  Future<int> deleteTreatmentPlan(String id) async {
    final db = await database;
    return await db.transaction((txn) async {
      await txn.delete(
        'treatment_zones',
        where: 'treatment_plan_id = ?',
        whereArgs: [id],
      );
      return await txn.delete(
        'treatment_plans',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // Statistics and analytics
  Future<Map<String, int>> getThermalDataStatistics() async {
    try {
      print('Получаем статистику из базы данных...');
      final db = await database;
      print('База данных получена, выполняем запрос...');

      final List<Map<String, dynamic>> result = await db.rawQuery('''
        SELECT zone, COUNT(*) as count
        FROM thermal_data
        GROUP BY zone
      ''');

      print('Результат запроса: $result');

      Map<String, int> stats = {};
      for (final row in result) {
        stats[row['zone']] = row['count'];
      }
      print('Статистика сформирована: $stats');
      return stats;
    } catch (e) {
      print('Ошибка получения статистики: $e');

      // Если база данных недоступна, считаем статистику из кэша
      if (_dataCache.isNotEmpty) {
        print('Считаем статистику из кэша...');
        Map<String, int> stats = {};
        for (final data in _dataCache) {
          stats[data.zone.name] = (stats[data.zone.name] ?? 0) + 1;
        }
        print('Статистика из кэша: $stats');
        return stats;
      }

      // Если кэш пуст, возвращаем пустую статистику
      print('Кэш пуст, возвращаем пустую статистику');
      return {};
    }
  }

  Future<Map<String, int>> getVerificationStatistics() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT result, COUNT(*) as count
      FROM verification_records
      GROUP BY result
    ''');

    Map<String, int> stats = {};
    for (final row in result) {
      stats[row['result']] = row['count'];
    }
    return stats;
  }

  /// Очищает всю базу данных
  Future<void> clearAllData() async {
    try {
      print('Очищаем всю базу данных...');
      final db = await database;

      await db.delete('thermal_data');
      await db.delete('verification_records');
      await db.delete('treatment_plans');

      // Очищаем кэш
      _dataCache.clear();

      print('База данных очищена успешно');
    } catch (e) {
      print('Ошибка очистки базы данных: $e');
      throw Exception('Ошибка очистки базы данных: $e');
    }
  }

  /// Удаляет дублированные записи из базы данных
  Future<int> removeDuplicateThermalData() async {
    try {
      print('Удаляем дублированные записи...');
      final db = await database;

      // Удаляем дублированные записи, оставляя только первую по ID
      final result = await db.rawDelete('''
        DELETE FROM thermal_data 
        WHERE id NOT IN (
          SELECT MIN(id) 
          FROM thermal_data 
          GROUP BY latitude, longitude, temperature
        )
      ''');

      print('Удалено $result дублированных записей');

      // Обновляем кэш
      await getAllThermalData();

      return result;
    } catch (e) {
      print('Ошибка удаления дублированных записей: $e');
      return 0;
    }
  }

  /// Получает общую статистику
  Future<Map<String, int>> getGeneralStatistics() async {
    try {
      final db = await database;

      final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM thermal_data',
      );
      final anomaliesResult = await db.rawQuery('''
        SELECT COUNT(*) as count FROM thermal_data 
        WHERE zone != 'normal'
      ''');
      final verifiedResult = await db.rawQuery('''
        SELECT COUNT(*) as count FROM thermal_data 
        WHERE verificationStatus = 'verified'
      ''');

      return {
        'total': totalResult.first['count'] as int,
        'anomalies': anomaliesResult.first['count'] as int,
        'verified': verifiedResult.first['count'] as int,
      };
    } catch (e) {
      print('Ошибка получения общей статистики: $e');
      return {'total': 0, 'anomalies': 0, 'verified': 0};
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
