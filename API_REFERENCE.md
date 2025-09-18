# Povelika API Reference

## Обзор

Povelika предоставляет комплексный API для работы с тепловизионными данными DJI Mavic 3T и планирования сельскохозяйственных обработок.

## Содержание

- [Модели данных](#модели-данных)
- [Сервисы](#сервисы)
- [Утилиты](#утилиты)
- [Константы](#константы)
- [Примеры использования](#примеры-использования)
- [Обработка ошибок](#обработка-ошибок)

## Модели данных

### ThermalData

Основная модель для хранения тепловых данных.

```dart
class ThermalData {
  final String id;                    // Уникальный идентификатор
  final double latitude;              // Широта
  final double longitude;             // Долгота
  final double temperature;           // Температура в °C
  final double? ndvi;                // NDVI индекс
  final DateTime timestamp;           // Время съемки
  final String imagePath;             // Путь к изображению
  final String? rjpegPath;           // Путь к R-JPEG файлу
  final TemperatureZone zone;         // Температурная зона
  final VerificationStatus verificationStatus; // Статус верификации
  final String? notes;               // Заметки
  final List<String> photoPaths;     // Пути к фотографиям
}
```

#### Методы

```dart
// Создание из JSON
factory ThermalData.fromJson(Map<String, dynamic> json)

// Конвертация в JSON
Map<String, dynamic> toJson()

// Копирование с изменениями
ThermalData copyWith({
  String? id,
  double? latitude,
  double? longitude,
  double? temperature,
  double? ndvi,
  DateTime? timestamp,
  String? imagePath,
  String? rjpegPath,
  TemperatureZone? zone,
  VerificationStatus? verificationStatus,
  String? notes,
  List<String>? photoPaths,
})
```

### TemperatureZone

Перечисление температурных зон.

```dart
enum TemperatureZone {
  normal,           // Нормальная (±1°C)
  lowAnomaly,       // Низкая аномалия (-1°C до -3°C)
  highAnomaly,      // Высокая аномалия (+1°C до +3°C)
  criticalHigh,     // Критически высокая (>+3°C)
  criticalLow,      // Критически низкая (<-3°C)
}
```

#### Расширения

```dart
extension TemperatureZoneExtension on TemperatureZone {
  String get displayName;    // Отображаемое название
  String get colorCode;      // HEX код цвета
}
```

### VerificationRecord

Модель для записи верификации.

```dart
class VerificationRecord {
  final String id;                    // Уникальный идентификатор
  final String thermalDataId;         // ID тепловых данных
  final DateTime timestamp;           // Время верификации
  final double groundTemperature;     // Температура на земле
  final String? groundPhotoPath;      // Путь к фото с земли
  final String? notes;               // Заметки
  final VerificationResult result;    // Результат верификации
  final List<String> additionalPhotoPaths; // Дополнительные фото
  final String? operatorName;        // Имя оператора
  final double? gpsAccuracy;         // Точность GPS
}
```

### TreatmentPlan

Модель плана обработок.

```dart
class TreatmentPlan {
  final String id;                    // Уникальный идентификатор
  final String name;                  // Название плана
  final DateTime createdAt;           // Дата создания
  final DateTime? scheduledDate;      // Запланированная дата
  final TreatmentStatus status;       // Статус плана
  final List<TreatmentZone> zones;    // Зоны обработки
  final String? notes;               // Заметки
  final String? operatorName;        // Имя оператора
}
```

### TreatmentZone

Модель зоны обработки.

```dart
class TreatmentZone {
  final String id;                    // Уникальный идентификатор
  final String name;                  // Название зоны
  final List<LatLng> coordinates;     // Координаты зоны
  final TreatmentType treatmentType;  // Тип обработки
  final double dosage;                // Дозировка
  final String dosageUnit;            // Единица измерения
  final String? productName;          // Название продукта
  final String? notes;               // Заметки
  final Priority priority;            // Приоритет
  final double area;                  // Площадь в гектарах
}
```

## Сервисы

### DatabaseService

Сервис для работы с базой данных SQLite.

```dart
class DatabaseService {
  // Тепловые данные
  Future<String> insertThermalData(ThermalData data);
  Future<List<ThermalData>> getAllThermalData();
  Future<ThermalData?> getThermalDataById(String id);
  Future<List<ThermalData>> getThermalDataByZone(TemperatureZone zone);
  Future<int> updateThermalData(ThermalData data);
  Future<int> deleteThermalData(String id);
  
  // Записи верификации
  Future<String> insertVerificationRecord(VerificationRecord record);
  Future<List<VerificationRecord>> getVerificationRecordsByThermalDataId(String thermalDataId);
  
  // Планы обработок
  Future<String> insertTreatmentPlan(TreatmentPlan plan);
  Future<List<TreatmentPlan>> getAllTreatmentPlans();
  Future<List<TreatmentZone>> getTreatmentZonesByPlanId(String planId);
  Future<int> updateTreatmentPlan(TreatmentPlan plan);
  Future<int> deleteTreatmentPlan(String id);
  
  // Статистика
  Future<Map<String, int>> getThermalDataStatistics();
  Future<Map<String, int>> getVerificationStatistics();
  
  // Закрытие соединения
  Future<void> close();
}
```

#### Примеры использования

```dart
final databaseService = DatabaseService();

// Вставка данных
final thermalData = ThermalData(
  id: '1',
  latitude: 55.7558,
  longitude: 37.6176,
  temperature: 22.5,
  timestamp: DateTime.now(),
  imagePath: '/path/to/image.jpg',
  zone: TemperatureZone.normal,
  verificationStatus: VerificationStatus.pending,
);
await databaseService.insertThermalData(thermalData);

// Получение данных
final allData = await databaseService.getAllThermalData();
final normalData = await databaseService.getThermalDataByZone(TemperatureZone.normal);

// Обновление данных
final updatedData = thermalData.copyWith(
  verificationStatus: VerificationStatus.verified,
);
await databaseService.updateThermalData(updatedData);

// Удаление данных
await databaseService.deleteThermalData('1');
```

### ThermalAnalysisService

Сервис для анализа тепловых данных.

```dart
class ThermalAnalysisService {
  // Анализ R-JPEG файлов
  Future<ThermalAnalysisResult> analyzeRjpegFile(String filePath);
  
  // Создание тепловых карт
  Future<img.Image> createThermalMap(
    List<TemperatureZoneAnalysis> zones, 
    int width, 
    int height
  );
}
```

#### ThermalAnalysisResult

```dart
class ThermalAnalysisResult {
  final bool success;                                    // Успешность операции
  final Map<String, dynamic>? thermalData;              // Тепловые данные
  final List<TemperatureZoneAnalysis>? temperatureZones; // Температурные зоны
  final int? imageWidth;                                // Ширина изображения
  final int? imageHeight;                               // Высота изображения
  final String? error;                                  // Сообщение об ошибке
}
```

#### TemperatureZoneAnalysis

```dart
class TemperatureZoneAnalysis {
  final int x;                          // X координата
  final int y;                          // Y координата
  final int width;                      // Ширина зоны
  final int height;                     // Высота зоны
  final double temperature;             // Температура
  final double temperatureDifference;   // Разница с базовой температурой
  final TemperatureZone zone;           // Тип зоны
}
```

#### Примеры использования

```dart
final analysisService = ThermalAnalysisService();

// Анализ файла
final result = await analysisService.analyzeRjpegFile('/path/to/file.jpg');

if (result.success) {
  print('Температурные зоны: ${result.temperatureZones?.length}');
  print('Размер изображения: ${result.imageWidth}x${result.imageHeight}');
} else {
  print('Ошибка анализа: ${result.error}');
}

// Создание тепловой карты
if (result.temperatureZones != null) {
  final thermalMap = await analysisService.createThermalMap(
    result.temperatureZones!,
    result.imageWidth!,
    result.imageHeight!,
  );
}
```

### FileService

Сервис для работы с файлами.

```dart
class FileService {
  // Директории
  Future<String> getDocumentsDirectory();
  Future<String> getTemporaryDirectoryPath();
  Future<String> createThermalDataDirectory();
  Future<String> createVerificationPhotosDirectory();
  
  // Работа с файлами
  Future<List<String>?> pickFiles({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  });
  Future<List<ThermalData>> importRjpegFiles(List<String> filePaths);
  Future<String?> saveFile(String sourcePath, String targetDirectory, String fileName);
  Future<String?> copyFile(String sourcePath, String targetPath);
  Future<bool> deleteFile(String filePath);
  Future<bool> fileExists(String filePath);
  Future<int> getFileSize(String filePath);
  
  // EXIF данные
  Future<Map<String, IfdTag>> readExifData(String filePath);
  
  // Резервное копирование
  Future<String?> createDatabaseBackup();
  Future<void> cleanupTempFiles();
  
  // Управление директориями
  Future<List<FileSystemEntity>> listFiles(String directoryPath);
  Future<bool> createDirectory(String path);
}
```

#### Примеры использования

```dart
final fileService = FileService();

// Выбор файлов
final filePaths = await fileService.pickFiles(
  allowedExtensions: ['jpg', 'jpeg'],
  allowMultiple: true,
);

// Импорт R-JPEG файлов
if (filePaths != null) {
  final thermalData = await fileService.importRjpegFiles(filePaths);
}

// Сохранение файла
final savedPath = await fileService.saveFile(
  '/source/path/file.jpg',
  '/target/directory',
  'new_file.jpg',
);

// Проверка существования файла
final exists = await fileService.fileExists('/path/to/file.jpg');

// Получение размера файла
final size = await fileService.getFileSize('/path/to/file.jpg');

// Чтение EXIF данных
final exifData = await fileService.readExifData('/path/to/file.jpg');
```

### ExportService

Сервис для экспорта данных.

```dart
class ExportService {
  // Экспорт в KML
  Future<String?> exportThermalDataToKml(List<ThermalData> thermalData);
  Future<String?> exportTreatmentPlanToKml(TreatmentPlan plan);
  
  // Экспорт в Shapefile
  Future<String?> exportTreatmentPlanToShapefile(TreatmentPlan plan);
  
  // Создание PDF отчетов
  Future<String?> createPdfReport({
    List<ThermalData>? thermalData,
    List<VerificationRecord>? verificationRecords,
    List<TreatmentPlan>? treatmentPlans,
    String? title,
  });
}
```

#### Примеры использования

```dart
final exportService = ExportService();

// Экспорт тепловых данных в KML
final thermalData = await databaseService.getAllThermalData();
final kmlPath = await exportService.exportThermalDataToKml(thermalData);

// Экспорт плана обработок в KML
final treatmentPlan = await databaseService.getAllTreatmentPlans();
if (treatmentPlan.isNotEmpty) {
  final planKmlPath = await exportService.exportTreatmentPlanToKml(treatmentPlan.first);
}

// Создание PDF отчета
final pdfPath = await exportService.createPdfReport(
  thermalData: thermalData,
  treatmentPlans: treatmentPlan,
  title: 'Отчет Povelika',
);
```

## Утилиты

### DataUtils

Утилиты для работы с данными.

```dart
class DataUtils {
  // Геометрические вычисления
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2);
  static Map<String, double> calculateCenterOfMass(List<ThermalData> points);
  static bool isPointInPolygon(double lat, double lon, List<Map<String, double>> polygon);
  static double calculatePolygonArea(List<Map<String, double>> polygon);
  
  // Группировка и фильтрация
  static Map<TemperatureZone, List<ThermalData>> groupByTemperatureZone(List<ThermalData> thermalData);
  static List<ThermalData> filterByRadius(List<ThermalData> thermalData, double centerLat, double centerLon, double radiusMeters);
  
  // Статистика
  static Map<String, dynamic> calculateThermalStatistics(List<ThermalData> thermalData);
  static Map<String, dynamic> calculateVerificationStatistics(List<VerificationRecord> records);
  static Map<String, dynamic> calculateTreatmentPlanStatistics(List<TreatmentPlan> plans);
  
  // Сортировка
  static List<ThermalData> sortByPriority(List<ThermalData> thermalData);
  static List<TreatmentPlan> sortPlansByPriority(List<TreatmentPlan> plans);
  
  // Форматирование
  static String formatTemperature(double temperature);
  static String formatCoordinates(double latitude, double longitude);
  static String formatArea(double areaHectares);
  static String formatDistance(double distanceMeters);
  static String formatDateTime(DateTime dateTime);
  static String formatDate(DateTime date);
  
  // Валидация
  static bool isTemperatureAnomalous(double temperature);
  static bool isTemperatureCritical(double temperature);
  
  // Рекомендации
  static double getRecommendedDosage(TreatmentType treatmentType);
  static String getRecommendedDosageUnit(TreatmentType treatmentType);
}
```

#### Примеры использования

```dart
// Вычисление расстояния
final distance = DataUtils.calculateDistance(55.7558, 37.6176, 55.7560, 37.6178);

// Группировка по температурным зонам
final groupedData = DataUtils.groupByTemperatureZone(thermalData);

// Фильтрация по радиусу
final nearbyData = DataUtils.filterByRadius(
  thermalData, 
  55.7558, 
  37.6176, 
  1000.0 // 1 км
);

// Вычисление статистики
final stats = DataUtils.calculateThermalStatistics(thermalData);
print('Средняя температура: ${stats['avgTemperature']}°C');

// Форматирование данных
final tempStr = DataUtils.formatTemperature(22.5); // "22.5°C"
final coordsStr = DataUtils.formatCoordinates(55.7558, 37.6176); // "55.755800, 37.617600"

// Валидация
final isAnomalous = DataUtils.isTemperatureAnomalous(25.0); // true
final isCritical = DataUtils.isTemperatureCritical(28.0); // true

// Рекомендации
final dosage = DataUtils.getRecommendedDosage(TreatmentType.biopreparation); // 200.0
final unit = DataUtils.getRecommendedDosageUnit(TreatmentType.biopreparation); // "мл/га"
```

### AppSettings

Утилиты для работы с настройками.

```dart
class AppSettings {
  // Инициализация
  Future<void> init();
  
  // Основные настройки
  String get userName;
  set userName(String value);
  String get language;
  set language(String value);
  bool get enableNotifications;
  set enableNotifications(bool value);
  
  // Настройки теплового анализа
  double get baseTemperature;
  set baseTemperature(double value);
  double get temperatureThreshold;
  set temperatureThreshold(double value);
  bool get enableAutoAnalysis;
  set enableAutoAnalysis(bool value);
  
  // Настройки GPS
  double get defaultGpsAccuracy;
  set defaultGpsAccuracy(double value);
  bool get enableLocationServices;
  set enableLocationServices(bool value);
  
  // Настройки карты
  double get defaultMapZoom;
  set defaultMapZoom(double value);
  String get mapProvider;
  set mapProvider(String value);
  
  // Настройки экспорта
  String get defaultExportFormat;
  set defaultExportFormat(String value);
  bool get includeMetadata;
  set includeMetadata(bool value);
  
  // Управление настройками
  Future<Map<String, dynamic>> exportSettings();
  Future<bool> importSettings(Map<String, dynamic> settings);
  Future<bool> resetToDefaults();
  Future<bool> backupSettings();
  Future<bool> restoreSettings();
}
```

#### Примеры использования

```dart
final settings = AppSettings();
await settings.init();

// Установка настроек
settings.userName = 'Иван Иванов';
settings.language = 'ru';
settings.enableNotifications = true;
settings.baseTemperature = 22.0;
settings.temperatureThreshold = 1.0;

// Получение настроек
final userName = settings.userName;
final language = settings.language;
final baseTemp = settings.baseTemperature;

// Экспорт настроек
final settingsData = await settings.exportSettings();

// Импорт настроек
final success = await settings.importSettings(settingsData);

// Сброс к значениям по умолчанию
await settings.resetToDefaults();
```

## Константы

### AppConstants

Константы приложения.

```dart
class AppConstants {
  // Название приложения
  static const String appName = 'Povelika';
  static const String appVersion = '1.0.0';
  
  // База данных
  static const String databaseName = 'povelika.db';
  static const int databaseVersion = 1;
  
  // Тепловые данные
  static const double baseTemperature = 22.0;
  static const double temperatureThreshold = 1.0;
  static const double criticalTemperatureThreshold = 3.0;
  
  // Точность GPS
  static const double defaultGpsAccuracy = 5.0;
  static const double maxGpsAccuracy = 20.0;
  
  // Размеры изображений
  static const int thermalImageWidth = 640;
  static const int thermalImageHeight = 512;
  static const int blockSize = 32;
  
  // Файлы
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'tiff', 'tif'];
  static const List<String> supportedThermalFormats = ['jpg', 'jpeg'];
  
  // Директории
  static const String thermalDataDir = 'thermal_data';
  static const String verificationPhotosDir = 'verification_photos';
  static const String backupsDir = 'backups';
  static const String exportsDir = 'exports';
  
  // Цвета температурных зон
  static const String normalZoneColor = '#4CAF50';
  static const String lowAnomalyZoneColor = '#2196F3';
  static const String highAnomalyZoneColor = '#FF9800';
  static const String criticalHighZoneColor = '#F44336';
  static const String criticalLowZoneColor = '#9C27B0';
  
  // Дозировки по умолчанию
  static const double defaultBiopreparationDosage = 200.0;
  static const double defaultPhytophageDosage = 500.0;
  static const double defaultFungicideDosage = 150.0;
  static const double defaultInsecticideDosage = 100.0;
  static const double defaultFertilizerDosage = 300.0;
  static const double defaultPreventiveDosage = 50.0;
  
  // Единицы измерения
  static const String dosageUnitMlPerHa = 'мл/га';
  static const String dosageUnitPcsPerHa = 'шт/га';
  static const String dosageUnitKgPerHa = 'кг/га';
  static const String dosageUnitLPerHa = 'л/га';
  
  // Ограничения производительности
  static const int maxThermalDataPoints = 10000;
  static const int maxVerificationRecords = 5000;
  static const int maxTreatmentPlans = 100;
  static const int maxTreatmentZonesPerPlan = 50;
  
  // Настройки карты
  static const double defaultMapZoom = 16.0;
  static const double minMapZoom = 10.0;
  static const double maxMapZoom = 20.0;
  
  // Настройки экспорта
  static const String kmlNamespace = 'http://www.opengis.net/kml/2.2';
  static const String defaultCoordinateSystem = 'WGS84';
}
```

## Примеры использования

### Полный workflow

```dart
import 'package:povelika/main.dart';

void main() async {
  // Инициализация сервисов
  final databaseService = DatabaseService();
  final fileService = FileService();
  final analysisService = ThermalAnalysisService();
  final exportService = ExportService();
  
  // 1. Импорт данных
  final filePaths = await fileService.pickFiles(
    allowedExtensions: ['jpg', 'jpeg'],
    allowMultiple: true,
  );
  
  if (filePaths != null) {
    final thermalData = await fileService.importRjpegFiles(filePaths);
    
    // 2. Сохранение в базу данных
    for (final data in thermalData) {
      await databaseService.insertThermalData(data);
    }
    
    // 3. Анализ данных
    final allData = await databaseService.getAllThermalData();
    final anomalousData = allData.where((data) => 
      data.zone != TemperatureZone.normal
    ).toList();
    
    // 4. Верификация
    for (final data in anomalousData) {
      final verificationRecord = VerificationRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        thermalDataId: data.id,
        timestamp: DateTime.now(),
        groundTemperature: data.temperature + 0.5,
        result: VerificationResult.confirmed,
        operatorName: 'Оператор',
        notes: 'Подтверждена аномалия',
      );
      
      await databaseService.insertVerificationRecord(verificationRecord);
      
      // Обновление статуса
      final updatedData = data.copyWith(
        verificationStatus: VerificationStatus.verified,
      );
      await databaseService.updateThermalData(updatedData);
    }
    
    // 5. Создание плана обработок
    final zones = anomalousData.map((data) {
      return TreatmentZone(
        id: 'zone_${data.id}',
        name: 'Зона ${data.temperature.toStringAsFixed(1)}°C',
        coordinates: [LatLng(latitude: data.latitude, longitude: data.longitude)],
        treatmentType: TreatmentType.biopreparation,
        dosage: 200.0,
        dosageUnit: 'мл/га',
        priority: Priority.high,
        area: 1.0,
      );
    }).toList();
    
    final treatmentPlan = TreatmentPlan(
      id: 'plan_${DateTime.now().millisecondsSinceEpoch}',
      name: 'План обработки',
      createdAt: DateTime.now(),
      status: TreatmentStatus.scheduled,
      zones: zones,
    );
    
    await databaseService.insertTreatmentPlan(treatmentPlan);
    
    // 6. Экспорт данных
    final kmlPath = await exportService.exportThermalDataToKml(allData);
    final pdfPath = await exportService.createPdfReport(
      thermalData: allData,
      treatmentPlans: [treatmentPlan],
      title: 'Отчет Povelika',
    );
    
    print('KML файл: $kmlPath');
    print('PDF отчет: $pdfPath');
  }
}
```

### Работа с настройками

```dart
final settings = AppSettings();
await settings.init();

// Настройка параметров
settings.baseTemperature = 22.0;
settings.temperatureThreshold = 1.0;
settings.enableAutoAnalysis = true;
settings.defaultExportFormat = 'kml';

// Получение настроек
final baseTemp = settings.baseTemperature;
final threshold = settings.temperatureThreshold;
final autoAnalysis = settings.enableAutoAnalysis;
```

### Обработка ошибок

```dart
try {
  final result = await analysisService.analyzeRjpegFile('/path/to/file.jpg');
  
  if (result.success) {
    print('Анализ успешен');
  } else {
    print('Ошибка анализа: ${result.error}');
  }
} catch (e) {
  print('Исключение: $e');
}
```

## Обработка ошибок

### Типы ошибок

1. **Ошибки файлов**: Файл не найден, неверный формат
2. **Ошибки базы данных**: Ошибки SQL, проблемы с подключением
3. **Ошибки анализа**: Проблемы с обработкой изображений
4. **Ошибки экспорта**: Проблемы с созданием файлов
5. **Ошибки валидации**: Некорректные данные

### Обработка исключений

```dart
try {
  // Операция, которая может вызвать исключение
  final result = await someAsyncOperation();
} catch (e) {
  // Обработка исключения
  print('Ошибка: $e');
  
  // Логирование
  // Показ пользователю
  // Восстановление состояния
}
```

### Результаты операций

```dart
// Использование результатов операций
final result = await analysisService.analyzeRjpegFile('/path/to/file.jpg');

if (result.success) {
  // Успешная операция
  processResult(result);
} else {
  // Обработка ошибки
  handleError(result.error);
}
```

---

**Povelika** - Точное земледелие с тепловизионным анализом 🚁🌱

*Версия API: 1.0.0*  
*Дата: 17 сентября 2024*
