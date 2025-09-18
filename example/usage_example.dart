// import 'package:flutter/material.dart';
// import 'package:povelika/main.dart';
import 'package:povelika/services/database_service.dart';
import 'package:povelika/services/thermal_analysis_service.dart';
import 'package:povelika/services/file_service.dart';
import 'package:povelika/services/export_service.dart';
import 'package:povelika/models/thermal_data.dart';
import 'package:povelika/models/verification_record.dart';
import 'package:povelika/models/treatment_plan.dart';
import 'package:povelika/utils/sample_data.dart';

/// Пример использования Povelika API
class PovelikaUsageExample {
  final DatabaseService _databaseService = DatabaseService();
  final ThermalAnalysisService _thermalAnalysisService =
      ThermalAnalysisService();
  final FileService _fileService = FileService();
  final ExportService _exportService = ExportService();

  /// Пример импорта тепловых данных
  Future<void> importThermalDataExample() async {
    print('=== Пример импорта тепловых данных ===');

    // 1. Выбор файлов с устройства
    final filePaths = await _fileService.pickFiles(
      allowedExtensions: ['jpg', 'jpeg'],
      allowMultiple: true,
    );

    if (filePaths != null && filePaths.isNotEmpty) {
      // 2. Анализ R-JPEG файлов
      final thermalDataList = await _fileService.importRjpegFiles(filePaths);

      // 3. Сохранение в базу данных
      for (final thermalData in thermalDataList) {
        await _databaseService.insertThermalData(thermalData);
        print(
          'Импортированы данные: ${thermalData.temperature}°C в зоне ${thermalData.zone.displayName}',
        );
      }

      print('Импортировано ${thermalDataList.length} записей тепловых данных');
    }
  }

  /// Пример анализа тепловых данных
  Future<void> analyzeThermalDataExample() async {
    print('=== Пример анализа тепловых данных ===');

    // 1. Получение всех тепловых данных
    final allData = await _databaseService.getAllThermalData();
    print('Всего записей в базе: ${allData.length}');

    // 2. Фильтрация по температурным зонам
    final highAnomalyData = allData
        .where((data) => data.zone == TemperatureZone.highAnomaly)
        .toList();
    print('Записей с высокой аномалией: ${highAnomalyData.length}');

    // 3. Анализ конкретного файла
    if (allData.isNotEmpty) {
      final sampleData = allData.first;
      if (sampleData.rjpegPath != null) {
        final analysisResult = await _thermalAnalysisService.analyzeRjpegFile(
          sampleData.rjpegPath!,
        );

        if (analysisResult.success) {
          print('Анализ файла успешен');
          print(
            'Размер изображения: ${analysisResult.imageWidth}x${analysisResult.imageHeight}',
          );
          print('Найдено зон: ${analysisResult.temperatureZones?.length ?? 0}');
        } else {
          print('Ошибка анализа: ${analysisResult.error}');
        }
      }
    }
  }

  /// Пример верификации данных
  Future<void> verificationExample() async {
    print('=== Пример верификации данных ===');

    // 1. Получение данных, требующих верификации
    final pendingData = await _databaseService.getAllThermalData();
    final unverifiedData = pendingData
        .where((data) => data.verificationStatus == VerificationStatus.pending)
        .toList();

    print('Данных, требующих верификации: ${unverifiedData.length}');

    // 2. Создание записи верификации
    if (unverifiedData.isNotEmpty) {
      final thermalData = unverifiedData.first;

      final verificationRecord = VerificationRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        thermalDataId: thermalData.id,
        timestamp: DateTime.now(),
        groundTemperature: thermalData.temperature + 0.5, // Симуляция измерения
        result: VerificationResult.confirmed,
        operatorName: 'Тестовый оператор',
        notes: 'Подтверждена аномалия на местности',
        gpsAccuracy: 3.2,
      );

      // 3. Сохранение записи верификации
      await _databaseService.insertVerificationRecord(verificationRecord);

      // 4. Обновление статуса тепловых данных
      final updatedThermalData = thermalData.copyWith(
        verificationStatus: VerificationStatus.verified,
      );
      await _databaseService.updateThermalData(updatedThermalData);

      print('Верификация сохранена для данных ID: ${thermalData.id}');
    }
  }

  /// Пример создания плана обработок
  Future<void> treatmentPlanningExample() async {
    print('=== Пример создания плана обработок ===');

    // 1. Получение верифицированных данных
    final allData = await _databaseService.getAllThermalData();
    final verifiedData = allData
        .where(
          (data) =>
              data.verificationStatus == VerificationStatus.verified &&
              data.zone != TemperatureZone.normal,
        )
        .toList();

    print('Верифицированных аномальных данных: ${verifiedData.length}');

    if (verifiedData.isNotEmpty) {
      // 2. Создание зон обработки
      final zones = verifiedData.map((data) {
        return TreatmentZone(
          id: 'zone_${data.id}',
          name: 'Зона ${data.temperature.toStringAsFixed(1)}°C',
          coordinates: [
            LatLng(latitude: data.latitude, longitude: data.longitude),
          ],
          treatmentType: data.zone == TemperatureZone.highAnomaly
              ? TreatmentType.biopreparation
              : TreatmentType.preventive,
          dosage: data.zone == TemperatureZone.highAnomaly ? 200.0 : 50.0,
          dosageUnit: 'мл/га',
          productName: data.zone == TemperatureZone.highAnomaly
              ? 'Bacillus thuringiensis'
              : 'Профилактический препарат',
          priority: data.zone == TemperatureZone.criticalHigh
              ? Priority.critical
              : Priority.high,
          area: 1.0, // Упрощенное значение
        );
      }).toList();

      // 3. Создание плана обработки
      final treatmentPlan = TreatmentPlan(
        id: 'plan_${DateTime.now().millisecondsSinceEpoch}',
        name:
            'План обработки - ${DateTime.now().day}.${DateTime.now().month}.${DateTime.now().year}',
        createdAt: DateTime.now(),
        scheduledDate: DateTime.now().add(const Duration(days: 1)),
        status: TreatmentStatus.scheduled,
        zones: zones,
        notes: 'План создан автоматически на основе тепловых данных',
        operatorName: 'Система',
      );

      // 4. Сохранение плана
      await _databaseService.insertTreatmentPlan(treatmentPlan);

      print('Создан план обработки с ${zones.length} зонами');
      print('Название плана: ${treatmentPlan.name}');
    }
  }

  /// Пример экспорта данных
  Future<void> exportExample() async {
    print('=== Пример экспорта данных ===');

    // 1. Получение данных для экспорта
    final thermalData = await _databaseService.getAllThermalData();
    final treatmentPlans = await _databaseService.getAllTreatmentPlans();

    // 2. Экспорт тепловых данных в KML
    final kmlContent = await _exportService.exportToKml(thermalData);
    print(
      'Тепловые данные экспортированы в KML: ${kmlContent.length} символов',
    );

    // 3. Экспорт планов обработок в KML (используем тепловые данные)
    if (treatmentPlans.isNotEmpty) {
      final planKmlContent = await _exportService.exportToKml(thermalData);
      print(
        'План обработки экспортирован в KML: ${planKmlContent.length} символов',
      );
    }

    // 4. Создание PDF отчета (заменяем на экспорт в JSON)
    final jsonContent = await _exportService.exportToJson(thermalData);
    print('Данные экспортированы в JSON: ${jsonContent.length} символов');
  }

  /// Пример работы с настройками
  Future<void> settingsExample() async {
    print('=== Пример работы с настройками ===');

    // Настройки будут доступны после добавления shared_preferences
    print('Функция настроек будет реализована в следующих версиях');
  }

  /// Пример загрузки тестовых данных
  Future<void> loadSampleDataExample() async {
    print('=== Пример загрузки тестовых данных ===');

    // 1. Загрузка тестовых тепловых данных
    final sampleThermalData = SampleData.getSampleThermalData();
    for (final data in sampleThermalData) {
      await _databaseService.insertThermalData(data);
    }
    print(
      'Загружено ${sampleThermalData.length} тестовых записей тепловых данных',
    );

    // 2. Загрузка тестовых записей верификации
    final sampleVerificationRecords = SampleData.getSampleVerificationRecords();
    for (final record in sampleVerificationRecords) {
      await _databaseService.insertVerificationRecord(record);
    }
    print(
      'Загружено ${sampleVerificationRecords.length} тестовых записей верификации',
    );

    // 3. Загрузка тестовых планов обработок
    final sampleTreatmentPlans = SampleData.getSampleTreatmentPlans();
    for (final plan in sampleTreatmentPlans) {
      await _databaseService.insertTreatmentPlan(plan);
    }
    print('Загружено ${sampleTreatmentPlans.length} тестовых планов обработок');
  }

  /// Запуск всех примеров
  Future<void> runAllExamples() async {
    print('🚁 Запуск примеров использования Povelika API');
    print('================================================');

    try {
      await loadSampleDataExample();
      print('');

      await analyzeThermalDataExample();
      print('');

      await verificationExample();
      print('');

      await treatmentPlanningExample();
      print('');

      await exportExample();
      print('');

      await settingsExample();
      print('');

      print('✅ Все примеры выполнены успешно!');
    } catch (e) {
      print('❌ Ошибка при выполнении примеров: $e');
    }
  }
}

/// Главная функция для запуска примеров
void main() async {
  final example = PovelikaUsageExample();
  await example.runAllExamples();
}
