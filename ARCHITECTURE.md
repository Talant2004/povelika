# Povelika - Архитектура системы

## Обзор архитектуры

Povelika построена на основе **Clean Architecture** с использованием **Flutter** и **Dart**. Система спроектирована для работы в оффлайн режиме на мобильных устройствах с ограниченными ресурсами.

## Принципы архитектуры

### 1. Разделение ответственности
- **Модели**: Представление данных
- **Сервисы**: Бизнес-логика
- **Экраны**: Пользовательский интерфейс
- **Утилиты**: Вспомогательные функции

### 2. Инверсия зависимостей
- Сервисы зависят от абстракций
- Легкое тестирование и замена компонентов
- Слабая связанность между модулями

### 3. Единственная ответственность
- Каждый класс имеет одну причину для изменения
- Четкое разделение функций
- Простота понимания и поддержки

## Структура проекта

```
lib/
├── models/                 # Слой данных
│   ├── thermal_data.dart
│   ├── verification_record.dart
│   └── treatment_plan.dart
├── services/               # Слой бизнес-логики
│   ├── database_service.dart
│   ├── thermal_analysis_service.dart
│   ├── file_service.dart
│   └── export_service.dart
├── screens/                # Слой представления
│   ├── home_screen.dart
│   ├── thermal_map_screen.dart
│   ├── verification_screen.dart
│   └── treatment_planning_screen.dart
├── widgets/                # Переиспользуемые компоненты
│   └── thermal_marker.dart
├── utils/                  # Утилиты
│   ├── constants.dart
│   ├── data_utils.dart
│   ├── app_settings.dart
│   └── sample_data.dart
└── main.dart               # Точка входа
```

## Слои архитектуры

### 1. Слой данных (Models)

#### ThermalData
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

#### VerificationRecord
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

### 2. Слой бизнес-логики (Services)

#### DatabaseService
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
```dart
class ThermalAnalysisService {
  // Анализ R-JPEG файлов
  Future<ThermalAnalysisResult> analyzeRjpegFile(String filePath);
  
  // Создание тепловых карт
  Future<img.Image> createThermalMap(List<TemperatureZoneAnalysis> zones, int width, int height);
}
```

#### FileService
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

### 3. Слой представления (Screens)

#### HomeScreen
- Главный экран приложения
- Статистика данных
- Быстрые действия
- Навигация по разделам

#### ThermalMapScreen
- Отображение тепловой карты
- Фильтрация данных
- Детали по точкам
- Интерактивные маркеры

#### VerificationScreen
- Список данных для верификации
- Форма верификации
- Фотофиксация
- Статусирование результатов

#### TreatmentPlanningScreen
- Создание планов обработок
- Управление зонами
- Настройка параметров
- Экспорт планов

### 4. Слой утилит (Utils)

#### DataUtils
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

## Паттерны проектирования

### 1. Singleton
```dart
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();
}
```

### 2. Factory
```dart
class ThermalDataFactory {
  static ThermalData createFromAnalysis(
    String filePath,
    Map<String, dynamic> thermalData,
    List<TemperatureZoneAnalysis> zones,
  ) {
    // Создание объекта ThermalData
  }
}
```

### 3. Builder
```dart
class TreatmentPlanBuilder {
  String? _name;
  List<TreatmentZone> _zones = [];
  
  TreatmentPlanBuilder setName(String name) {
    _name = name;
    return this;
  }
  
  TreatmentPlanBuilder addZone(TreatmentZone zone) {
    _zones.add(zone);
    return this;
  }
  
  TreatmentPlan build() {
    return TreatmentPlan(
      name: _name!,
      zones: _zones,
      // ... другие параметры
    );
  }
}
```

### 4. Observer
```dart
class ThermalDataNotifier extends ChangeNotifier {
  List<ThermalData> _thermalData = [];
  
  List<ThermalData> get thermalData => _thermalData;
  
  void addThermalData(ThermalData data) {
    _thermalData.add(data);
    notifyListeners();
  }
  
  void updateThermalData(ThermalData data) {
    final index = _thermalData.indexWhere((d) => d.id == data.id);
    if (index != -1) {
      _thermalData[index] = data;
      notifyListeners();
    }
  }
}
```

## Управление состоянием

### Provider Pattern
```dart
class PovelikaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DatabaseService>(
          create: (_) => DatabaseService(),
        ),
        ChangeNotifierProvider<ThermalDataNotifier>(
          create: (_) => ThermalDataNotifier(),
        ),
      ],
      child: MaterialApp(
        home: HomeScreen(),
      ),
    );
  }
}
```

### State Management
```dart
class ThermalMapScreen extends StatefulWidget {
  @override
  State<ThermalMapScreen> createState() => _ThermalMapScreenState();
}

class _ThermalMapScreenState extends State<ThermalMapScreen> {
  List<ThermalData> _thermalData = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadThermalData();
  }
  
  Future<void> _loadThermalData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final data = await DatabaseService().getAllThermalData();
      setState(() {
        _thermalData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Обработка ошибки
    }
  }
}
```

## Обработка ошибок

### Try-Catch блоки
```dart
Future<void> importThermalData() async {
  try {
    final filePaths = await _fileService.pickFiles();
    if (filePaths != null) {
      final thermalData = await _fileService.importRjpegFiles(filePaths);
      for (final data in thermalData) {
        await _databaseService.insertThermalData(data);
      }
    }
  } catch (e) {
    // Логирование ошибки
    print('Ошибка импорта: $e');
    
    // Показ пользователю
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ошибка импорта данных: $e')),
    );
  }
}
```

### Результаты операций
```dart
class ThermalAnalysisResult {
  final bool success;
  final Map<String, dynamic>? thermalData;
  final List<TemperatureZoneAnalysis>? temperatureZones;
  final int? imageWidth;
  final int? imageHeight;
  final String? error;
  
  ThermalAnalysisResult({
    required this.success,
    this.thermalData,
    this.temperatureZones,
    this.imageWidth,
    this.imageHeight,
    this.error,
  });
}
```

## Производительность

### Ленивая загрузка
```dart
class ThermalDataList extends StatefulWidget {
  @override
  State<ThermalDataList> createState() => _ThermalDataListState();
}

class _ThermalDataListState extends State<ThermalDataList> {
  List<ThermalData> _thermalData = [];
  bool _isLoading = false;
  int _currentPage = 0;
  static const int _pageSize = 50;
  
  @override
  void initState() {
    super.initState();
    _loadMoreData();
  }
  
  Future<void> _loadMoreData() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final newData = await _databaseService.getThermalDataPage(
        page: _currentPage,
        pageSize: _pageSize,
      );
      
      setState(() {
        _thermalData.addAll(newData);
        _currentPage++;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
```

### Кэширование
```dart
class ThermalDataCache {
  static final Map<String, ThermalData> _cache = {};
  static const int _maxCacheSize = 1000;
  
  static ThermalData? get(String id) {
    return _cache[id];
  }
  
  static void put(String id, ThermalData data) {
    if (_cache.length >= _maxCacheSize) {
      _cache.remove(_cache.keys.first);
    }
    _cache[id] = data;
  }
  
  static void clear() {
    _cache.clear();
  }
}
```

## Тестирование

### Unit тесты
```dart
void main() {
  group('DataUtils', () {
    test('calculateDistance should return correct distance', () {
      final distance = DataUtils.calculateDistance(0, 0, 1, 1);
      expect(distance, closeTo(157249.4, 0.1));
    });
    
    test('isTemperatureAnomalous should return true for anomalous temperature', () {
      final isAnomalous = DataUtils.isTemperatureAnomalous(25.0);
      expect(isAnomalous, true);
    });
  });
}
```

### Widget тесты
```dart
void main() {
  testWidgets('ThermalMapScreen should display thermal data', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ThermalMapScreen(),
      ),
    );
    
    expect(find.text('Тепловая карта'), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
  });
}
```

### Integration тесты
```dart
void main() {
  group('Thermal Data Workflow', () {
    testWidgets('Complete workflow from import to export', (WidgetTester tester) async {
      // Тест полного workflow
    });
  });
}
```

## Безопасность

### Валидация данных
```dart
class ThermalDataValidator {
  static String? validateTemperature(double temperature) {
    if (temperature < -50 || temperature > 100) {
      return 'Температура должна быть в диапазоне -50°C до 100°C';
    }
    return null;
  }
  
  static String? validateCoordinates(double latitude, double longitude) {
    if (latitude < -90 || latitude > 90) {
      return 'Широта должна быть в диапазоне -90° до 90°';
    }
    if (longitude < -180 || longitude > 180) {
      return 'Долгота должна быть в диапазоне -180° до 180°';
    }
    return null;
  }
}
```

### Шифрование данных
```dart
class DataEncryption {
  static String encrypt(String data) {
    // Реализация шифрования
    return data;
  }
  
  static String decrypt(String encryptedData) {
    // Реализация расшифровки
    return encryptedData;
  }
}
```

## Масштабируемость

### Модульная архитектура
- Каждый сервис может быть заменен
- Легкое добавление новых функций
- Независимое тестирование компонентов

### Конфигурируемость
- Настройки через AppSettings
- Константы в Constants
- Легкая адаптация под разные требования

### Расширяемость
- Новые типы обработок
- Дополнительные форматы экспорта
- Интеграция с внешними системами

## Заключение

Архитектура Povelika обеспечивает:

- **Читаемость**: Понятная структура кода
- **Тестируемость**: Легкое написание тестов
- **Масштабируемость**: Простое добавление функций
- **Производительность**: Оптимизация для мобильных устройств
- **Безопасность**: Защита данных и валидация
- **Поддерживаемость**: Простота внесения изменений

Архитектура следует принципам SOLID и Clean Architecture, обеспечивая высокое качество кода и удобство разработки.

---

**Povelika** - Точное земледелие с тепловизионным анализом 🚁🌱

*Версия архитектуры: 1.0.0*  
*Дата: 17 сентября 2024*
