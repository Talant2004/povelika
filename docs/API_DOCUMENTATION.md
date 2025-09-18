# Povelika API Documentation

## Обзор

Povelika предоставляет комплексный API для работы с тепловизионными данными DJI Mavic 3T и планирования сельскохозяйственных обработок.

## Основные компоненты

### 1. Модели данных

#### ThermalData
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

#### TemperatureZone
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

#### VerificationRecord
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

#### TreatmentPlan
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

### 2. Сервисы

#### DatabaseService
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
}
```

#### ThermalAnalysisService
Сервис для анализа тепловых данных.

```dart
class ThermalAnalysisService {
  // Анализ R-JPEG файлов
  Future<ThermalAnalysisResult> analyzeRjpegFile(String filePath);
  
  // Создание тепловых карт
  Future<img.Image> createThermalMap(List<TemperatureZoneAnalysis> zones, int width, int height);
}
```

#### FileService
Сервис для работы с файлами.

```dart
class FileService {
  // Директории
  Future<String> getDocumentsDirectory();
  Future<String> getTemporaryDirectoryPath();
  Future<String> createThermalDataDirectory();
  Future<String> createVerificationPhotosDirectory();
  
  // Работа с файлами
  Future<List<String>?> pickFiles({List<String>? allowedExtensions, bool allowMultiple = false});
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
}
```

#### ExportService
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

### 3. Утилиты

#### DataUtils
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

#### AppSettings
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

## Примеры использования

### Импорт тепловых данных

```dart
final fileService = FileService();
final databaseService = DatabaseService();

// Выбор файлов
final filePaths = await fileService.pickFiles(
  allowedExtensions: ['jpg', 'jpeg'],
  allowMultiple: true,
);

if (filePaths != null) {
  // Импорт и анализ
  final thermalDataList = await fileService.importRjpegFiles(filePaths);
  
  // Сохранение в базу данных
  for (final data in thermalDataList) {
    await databaseService.insertThermalData(data);
  }
}
```

### Анализ тепловых данных

```dart
final thermalAnalysisService = ThermalAnalysisService();

// Анализ R-JPEG файла
final result = await thermalAnalysisService.analyzeRjpegFile('/path/to/file.jpg');

if (result.success) {
  print('Температурные зоны: ${result.temperatureZones?.length}');
  print('Размер изображения: ${result.imageWidth}x${result.imageHeight}');
} else {
  print('Ошибка анализа: ${result.error}');
}
```

### Создание плана обработок

```dart
final databaseService = DatabaseService();

// Получение данных для обработки
final thermalData = await databaseService.getAllThermalData();
final anomalousData = thermalData.where((data) => 
  data.zone != TemperatureZone.normal
).toList();

// Создание зон обработки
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

// Создание плана
final plan = TreatmentPlan(
  id: 'plan_${DateTime.now().millisecondsSinceEpoch}',
  name: 'План обработки',
  createdAt: DateTime.now(),
  status: TreatmentStatus.scheduled,
  zones: zones,
);

// Сохранение плана
await databaseService.insertTreatmentPlan(plan);
```

### Экспорт данных

```dart
final exportService = ExportService();
final databaseService = DatabaseService();

// Получение данных
final thermalData = await databaseService.getAllThermalData();
final treatmentPlans = await databaseService.getAllTreatmentPlans();

// Экспорт в KML
final kmlPath = await exportService.exportThermalDataToKml(thermalData);
print('KML файл: $kmlPath');

// Создание PDF отчета
final pdfPath = await exportService.createPdfReport(
  thermalData: thermalData,
  treatmentPlans: treatmentPlans,
  title: 'Отчет Povelika',
);
print('PDF отчет: $pdfPath');
```

## Обработка ошибок

Все методы API могут выбрасывать исключения. Рекомендуется использовать try-catch блоки:

```dart
try {
  final result = await databaseService.insertThermalData(thermalData);
  print('Данные сохранены: $result');
} catch (e) {
  print('Ошибка сохранения: $e');
  // Обработка ошибки
}
```

## Производительность

### Рекомендации по оптимизации

1. **Пакетная обработка**: Группируйте операции с базой данных
2. **Кэширование**: Используйте кэш для часто запрашиваемых данных
3. **Асинхронность**: Все операции выполняются асинхронно
4. **Ограничения**: Соблюдайте лимиты на количество записей

### Ограничения

- Максимум тепловых данных: 10,000 записей
- Максимум записей верификации: 5,000 записей
- Максимум планов обработок: 100 планов
- Максимум зон в плане: 50 зон

## Безопасность

### Защита данных

1. **Шифрование**: Чувствительные данные шифруются
2. **Локальное хранение**: Данные хранятся только на устройстве
3. **Резервное копирование**: Автоматическое создание бэкапов
4. **Очистка**: Автоматическая очистка временных файлов

### Регулятивные требования

- Соответствие требованиям Росавиации
- Remote ID через MaVLink
- Хранение данных в течение 3 лет

## Поддержка

Для получения поддержки:
- Создайте issue в репозитории
- Опишите проблему с деталями
- Приложите логи приложения

## Лицензия

MIT License - см. файл LICENSE для подробностей.
