# Povelika - Руководство по тестированию

## Обзор

Povelika использует комплексный подход к тестированию, включающий unit тесты, widget тесты, integration тесты и тестирование производительности.

## Структура тестов

```
test/
├── unit/                    # Unit тесты
│   ├── models/
│   ├── services/
│   └── utils/
├── widget/                  # Widget тесты
│   ├── screens/
│   └── widgets/
├── integration/             # Integration тесты
│   └── workflows/
├── performance/             # Тесты производительности
│   └── benchmarks/
└── mocks/                   # Моки и заглушки
    └── mock_services.dart
```

## Unit тесты

### Тестирование моделей

#### ThermalData тесты

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/models/thermal_data.dart';

void main() {
  group('ThermalData', () {
    test('should create ThermalData from JSON', () {
      final json = {
        'id': '1',
        'latitude': 55.7558,
        'longitude': 37.6176,
        'temperature': 22.5,
        'ndvi': 0.65,
        'timestamp': 1640995200000,
        'imagePath': '/path/to/image.jpg',
        'rjpegPath': '/path/to/image_r.jpg',
        'zone': 'normal',
        'verificationStatus': 'pending',
        'notes': 'Test data',
        'photoPaths': ['/path/to/photo1.jpg'],
      };
      
      final thermalData = ThermalData.fromJson(json);
      
      expect(thermalData.id, '1');
      expect(thermalData.latitude, 55.7558);
      expect(thermalData.longitude, 37.6176);
      expect(thermalData.temperature, 22.5);
      expect(thermalData.zone, TemperatureZone.normal);
      expect(thermalData.verificationStatus, VerificationStatus.pending);
    });
    
    test('should convert ThermalData to JSON', () {
      final thermalData = ThermalData(
        id: '1',
        latitude: 55.7558,
        longitude: 37.6176,
        temperature: 22.5,
        ndvi: 0.65,
        timestamp: DateTime.fromMillisecondsSinceEpoch(1640995200000),
        imagePath: '/path/to/image.jpg',
        rjpegPath: '/path/to/image_r.jpg',
        zone: TemperatureZone.normal,
        verificationStatus: VerificationStatus.pending,
        notes: 'Test data',
        photoPaths: ['/path/to/photo1.jpg'],
      );
      
      final json = thermalData.toJson();
      
      expect(json['id'], '1');
      expect(json['latitude'], 55.7558);
      expect(json['longitude'], 37.6176);
      expect(json['temperature'], 22.5);
      expect(json['zone'], 'normal');
      expect(json['verificationStatus'], 'pending');
    });
    
    test('should create copy with changes', () {
      final original = ThermalData(
        id: '1',
        latitude: 55.7558,
        longitude: 37.6176,
        temperature: 22.5,
        timestamp: DateTime.now(),
        imagePath: '/path/to/image.jpg',
        zone: TemperatureZone.normal,
        verificationStatus: VerificationStatus.pending,
      );
      
      final updated = original.copyWith(
        temperature: 25.0,
        zone: TemperatureZone.highAnomaly,
        verificationStatus: VerificationStatus.verified,
      );
      
      expect(updated.id, original.id);
      expect(updated.temperature, 25.0);
      expect(updated.zone, TemperatureZone.highAnomaly);
      expect(updated.verificationStatus, VerificationStatus.verified);
    });
  });
}
```

#### TemperatureZone тесты

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/models/thermal_data.dart';

void main() {
  group('TemperatureZone', () {
    test('should have correct display names', () {
      expect(TemperatureZone.normal.displayName, 'Нормальная');
      expect(TemperatureZone.lowAnomaly.displayName, 'Низкая аномалия (-1°C до -3°C)');
      expect(TemperatureZone.highAnomaly.displayName, 'Высокая аномалия (+1°C до +3°C)');
      expect(TemperatureZone.criticalHigh.displayName, 'Критически высокая (>+3°C)');
      expect(TemperatureZone.criticalLow.displayName, 'Критически низкая (<-3°C)');
    });
    
    test('should have correct color codes', () {
      expect(TemperatureZone.normal.colorCode, '#4CAF50');
      expect(TemperatureZone.lowAnomaly.colorCode, '#2196F3');
      expect(TemperatureZone.highAnomaly.colorCode, '#FF9800');
      expect(TemperatureZone.criticalHigh.colorCode, '#F44336');
      expect(TemperatureZone.criticalLow.colorCode, '#9C27B0');
    });
  });
}
```

### Тестирование сервисов

#### DatabaseService тесты

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:povelika/services/database_service.dart';
import 'package:povelika/models/thermal_data.dart';

void main() {
  group('DatabaseService', () {
    late DatabaseService databaseService;
    
    setUpAll(() {
      // Инициализация SQLite для тестов
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });
    
    setUp(() async {
      databaseService = DatabaseService();
    });
    
    tearDown(() async {
      await databaseService.close();
    });
    
    test('should insert and retrieve thermal data', () async {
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
      
      // Вставка
      final insertedId = await databaseService.insertThermalData(thermalData);
      expect(insertedId, '1');
      
      // Получение
      final retrievedData = await databaseService.getThermalDataById('1');
      expect(retrievedData, isNotNull);
      expect(retrievedData!.id, '1');
      expect(retrievedData.temperature, 22.5);
    });
    
    test('should update thermal data', () async {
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
      
      final updatedData = thermalData.copyWith(
        temperature: 25.0,
        verificationStatus: VerificationStatus.verified,
      );
      
      final result = await databaseService.updateThermalData(updatedData);
      expect(result, 1);
      
      final retrievedData = await databaseService.getThermalDataById('1');
      expect(retrievedData!.temperature, 25.0);
      expect(retrievedData.verificationStatus, VerificationStatus.verified);
    });
    
    test('should delete thermal data', () async {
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
      
      final result = await databaseService.deleteThermalData('1');
      expect(result, 1);
      
      final retrievedData = await databaseService.getThermalDataById('1');
      expect(retrievedData, isNull);
    });
    
    test('should get thermal data by zone', () async {
      final normalData = ThermalData(
        id: '1',
        latitude: 55.7558,
        longitude: 37.6176,
        temperature: 22.5,
        timestamp: DateTime.now(),
        imagePath: '/path/to/image1.jpg',
        zone: TemperatureZone.normal,
        verificationStatus: VerificationStatus.pending,
      );
      
      final anomalyData = ThermalData(
        id: '2',
        latitude: 55.7560,
        longitude: 37.6178,
        temperature: 25.5,
        timestamp: DateTime.now(),
        imagePath: '/path/to/image2.jpg',
        zone: TemperatureZone.highAnomaly,
        verificationStatus: VerificationStatus.pending,
      );
      
      await databaseService.insertThermalData(normalData);
      await databaseService.insertThermalData(anomalyData);
      
      final normalZoneData = await databaseService.getThermalDataByZone(TemperatureZone.normal);
      expect(normalZoneData.length, 1);
      expect(normalZoneData.first.id, '1');
      
      final anomalyZoneData = await databaseService.getThermalDataByZone(TemperatureZone.highAnomaly);
      expect(anomalyZoneData.length, 1);
      expect(anomalyZoneData.first.id, '2');
    });
  });
}
```

#### ThermalAnalysisService тесты

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/services/thermal_analysis_service.dart';
import 'dart:io';

void main() {
  group('ThermalAnalysisService', () {
    late ThermalAnalysisService analysisService;
    
    setUp(() {
      analysisService = ThermalAnalysisService();
    });
    
    test('should analyze R-JPEG file successfully', () async {
      // Создание тестового файла
      final testFile = File('test_thermal.jpg');
      await testFile.writeAsBytes(List.generate(1000, (i) => i % 256));
      
      try {
        final result = await analysisService.analyzeRjpegFile(testFile.path);
        
        expect(result.success, true);
        expect(result.thermalData, isNotNull);
        expect(result.imageWidth, isNotNull);
        expect(result.imageHeight, isNotNull);
      } finally {
        // Очистка тестового файла
        if (await testFile.exists()) {
          await testFile.delete();
        }
      }
    });
    
    test('should handle file not found error', () async {
      final result = await analysisService.analyzeRjpegFile('/nonexistent/file.jpg');
      
      expect(result.success, false);
      expect(result.error, isNotNull);
      expect(result.error, contains('Файл не найден'));
    });
    
    test('should create thermal map', () async {
      final zones = [
        TemperatureZoneAnalysis(
          x: 0,
          y: 0,
          width: 100,
          height: 100,
          temperature: 25.0,
          temperatureDifference: 3.0,
          zone: TemperatureZone.highAnomaly,
        ),
      ];
      
      final thermalMap = await analysisService.createThermalMap(zones, 200, 200);
      
      expect(thermalMap.width, 200);
      expect(thermalMap.height, 200);
    });
  });
}
```

### Тестирование утилит

#### DataUtils тесты

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/utils/data_utils.dart';
import 'package:povelika/models/thermal_data.dart';

void main() {
  group('DataUtils', () {
    test('should calculate distance correctly', () {
      final distance = DataUtils.calculateDistance(0, 0, 1, 1);
      expect(distance, closeTo(157249.4, 0.1));
    });
    
    test('should calculate center of mass', () {
      final points = [
        ThermalData(
          id: '1',
          latitude: 0,
          longitude: 0,
          temperature: 20.0,
          timestamp: DateTime.now(),
          imagePath: '/path1.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '2',
          latitude: 2,
          longitude: 2,
          temperature: 25.0,
          timestamp: DateTime.now(),
          imagePath: '/path2.jpg',
          zone: TemperatureZone.highAnomaly,
          verificationStatus: VerificationStatus.pending,
        ),
      ];
      
      final center = DataUtils.calculateCenterOfMass(points);
      expect(center['latitude'], 1.0);
      expect(center['longitude'], 1.0);
    });
    
    test('should group by temperature zone', () {
      final points = [
        ThermalData(
          id: '1',
          latitude: 0,
          longitude: 0,
          temperature: 20.0,
          timestamp: DateTime.now(),
          imagePath: '/path1.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '2',
          latitude: 1,
          longitude: 1,
          temperature: 25.0,
          timestamp: DateTime.now(),
          imagePath: '/path2.jpg',
          zone: TemperatureZone.highAnomaly,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '3',
          latitude: 2,
          longitude: 2,
          temperature: 20.5,
          timestamp: DateTime.now(),
          imagePath: '/path3.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        ),
      ];
      
      final grouped = DataUtils.groupByTemperatureZone(points);
      
      expect(grouped[TemperatureZone.normal]!.length, 2);
      expect(grouped[TemperatureZone.highAnomaly]!.length, 1);
    });
    
    test('should filter by radius', () {
      final points = [
        ThermalData(
          id: '1',
          latitude: 0,
          longitude: 0,
          temperature: 20.0,
          timestamp: DateTime.now(),
          imagePath: '/path1.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '2',
          latitude: 0.001,
          longitude: 0.001,
          temperature: 25.0,
          timestamp: DateTime.now(),
          imagePath: '/path2.jpg',
          zone: TemperatureZone.highAnomaly,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '3',
          latitude: 1,
          longitude: 1,
          temperature: 20.5,
          timestamp: DateTime.now(),
          imagePath: '/path3.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        ),
      ];
      
      final filtered = DataUtils.filterByRadius(points, 0, 0, 1000);
      
      expect(filtered.length, 2);
      expect(filtered.any((p) => p.id == '1'), true);
      expect(filtered.any((p) => p.id == '2'), true);
      expect(filtered.any((p) => p.id == '3'), false);
    });
    
    test('should calculate thermal statistics', () {
      final points = [
        ThermalData(
          id: '1',
          latitude: 0,
          longitude: 0,
          temperature: 20.0,
          timestamp: DateTime.now(),
          imagePath: '/path1.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '2',
          latitude: 1,
          longitude: 1,
          temperature: 25.0,
          timestamp: DateTime.now(),
          imagePath: '/path2.jpg',
          zone: TemperatureZone.highAnomaly,
          verificationStatus: VerificationStatus.pending,
        ),
        ThermalData(
          id: '3',
          latitude: 2,
          longitude: 2,
          temperature: 30.0,
          timestamp: DateTime.now(),
          imagePath: '/path3.jpg',
          zone: TemperatureZone.criticalHigh,
          verificationStatus: VerificationStatus.pending,
        ),
      ];
      
      final stats = DataUtils.calculateThermalStatistics(points);
      
      expect(stats['count'], 3);
      expect(stats['avgTemperature'], 25.0);
      expect(stats['minTemperature'], 20.0);
      expect(stats['maxTemperature'], 30.0);
      expect(stats['zones']['normal'], 1);
      expect(stats['zones']['highAnomaly'], 1);
      expect(stats['zones']['criticalHigh'], 1);
    });
    
    test('should format data correctly', () {
      expect(DataUtils.formatTemperature(22.5), '22.5°C');
      expect(DataUtils.formatCoordinates(55.7558, 37.6176), '55.755800, 37.617600');
      expect(DataUtils.formatArea(1.5), '1.50 га');
      expect(DataUtils.formatDistance(1500), '1.50 км');
    });
    
    test('should validate temperature', () {
      expect(DataUtils.isTemperatureAnomalous(22.0), false);
      expect(DataUtils.isTemperatureAnomalous(25.0), true);
      expect(DataUtils.isTemperatureCritical(22.0), false);
      expect(DataUtils.isTemperatureCritical(28.0), true);
    });
  });
}
```

## Widget тесты

### Тестирование экранов

#### HomeScreen тесты

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/screens/home_screen.dart';
import 'package:povelika/services/database_service.dart';

void main() {
  group('HomeScreen', () {
    testWidgets('should display welcome message', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(),
        ),
      );
      
      expect(find.text('Добро пожаловать в Povelika'), findsOneWidget);
      expect(find.text('Povelika - Тепловизионный анализ'), findsOneWidget);
    });
    
    testWidgets('should display quick action buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(),
        ),
      );
      
      expect(find.text('Тепловая карта'), findsOneWidget);
      expect(find.text('Верификация'), findsOneWidget);
      expect(find.text('Планирование обработок'), findsOneWidget);
      expect(find.text('Отчеты'), findsOneWidget);
    });
    
    testWidgets('should display floating action button', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(),
        ),
      );
      
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
    
    testWidgets('should show import dialog when FAB is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(),
        ),
      );
      
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      
      expect(find.text('Импорт данных'), findsOneWidget);
      expect(find.text('SD-карта'), findsOneWidget);
      expect(find.text('DJI SDK'), findsOneWidget);
    });
  });
}
```

#### ThermalMapScreen тесты

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/screens/thermal_map_screen.dart';

void main() {
  group('ThermalMapScreen', () {
    testWidgets('should display thermal map', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ThermalMapScreen(),
        ),
      );
      
      expect(find.text('Тепловая карта'), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
    });
    
    testWidgets('should display legend', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ThermalMapScreen(),
        ),
      );
      
      expect(find.text('Легенда температурных зон'), findsOneWidget);
    });
    
    testWidgets('should display filter button', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ThermalMapScreen(),
        ),
      );
      
      expect(find.byIcon(Icons.filter_list), findsOneWidget);
    });
    
    testWidgets('should show filter dialog when filter button is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ThermalMapScreen(),
        ),
      );
      
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      
      expect(find.text('Фильтр данных'), findsOneWidget);
    });
  });
}
```

### Тестирование виджетов

#### ThermalMarker тесты

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/widgets/thermal_marker.dart';
import 'package:povelika/models/thermal_data.dart';

void main() {
  group('ThermalMarker', () {
    testWidgets('should display marker with correct color', (WidgetTester tester) async {
      final thermalData = ThermalData(
        id: '1',
        latitude: 55.7558,
        longitude: 37.6176,
        temperature: 25.0,
        timestamp: DateTime.now(),
        imagePath: '/path/to/image.jpg',
        zone: TemperatureZone.highAnomaly,
        verificationStatus: VerificationStatus.pending,
      );
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ThermalMarker(
              thermalData: thermalData,
              onTap: () {},
            ),
          ),
        ),
      );
      
      expect(find.byType(Container), findsOneWidget);
    });
    
    testWidgets('should call onTap when tapped', (WidgetTester tester) async {
      bool tapped = false;
      
      final thermalData = ThermalData(
        id: '1',
        latitude: 55.7558,
        longitude: 37.6176,
        temperature: 25.0,
        timestamp: DateTime.now(),
        imagePath: '/path/to/image.jpg',
        zone: TemperatureZone.highAnomaly,
        verificationStatus: VerificationStatus.pending,
      );
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ThermalMarker(
              thermalData: thermalData,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );
      
      await tester.tap(find.byType(ThermalMarker));
      
      expect(tapped, true);
    });
  });
}
```

## Integration тесты

### Тестирование полного workflow

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:povelika/main.dart';
import 'package:povelika/services/database_service.dart';
import 'package:povelika/services/file_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('Povelika Integration Tests', () {
    testWidgets('Complete thermal data workflow', (WidgetTester tester) async {
      // Запуск приложения
      await tester.pumpWidget(PovelikaApp());
      await tester.pumpAndSettle();
      
      // Проверка главного экрана
      expect(find.text('Добро пожаловать в Povelika'), findsOneWidget);
      
      // Переход к тепловой карте
      await tester.tap(find.text('Тепловая карта'));
      await tester.pumpAndSettle();
      
      expect(find.text('Тепловая карта'), findsOneWidget);
      
      // Переход к верификации
      await tester.tap(find.text('Верификация'));
      await tester.pumpAndSettle();
      
      expect(find.text('Верификация данных'), findsOneWidget);
      
      // Переход к планированию
      await tester.tap(find.text('Планирование обработок'));
      await tester.pumpAndSettle();
      
      expect(find.text('Планирование обработок'), findsOneWidget);
      
      // Возврат на главный экран
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      
      expect(find.text('Добро пожаловать в Povelika'), findsOneWidget);
    });
    
    testWidgets('Import and analyze thermal data', (WidgetTester tester) async {
      await tester.pumpWidget(PovelikaApp());
      await tester.pumpAndSettle();
      
      // Нажатие на FAB для импорта
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      
      expect(find.text('Импорт данных'), findsOneWidget);
      
      // Выбор SD-карты
      await tester.tap(find.text('SD-карта'));
      await tester.pumpAndSettle();
      
      // Проверка, что диалог закрылся
      expect(find.text('Импорт данных'), findsNothing);
    });
  });
}
```

## Тесты производительности

### Бенчмарки

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/services/database_service.dart';
import 'package:povelika/services/thermal_analysis_service.dart';
import 'package:povelika/models/thermal_data.dart';
import 'package:povelika/utils/data_utils.dart';

void main() {
  group('Performance Tests', () {
    test('Database insert performance', () async {
      final databaseService = DatabaseService();
      final stopwatch = Stopwatch()..start();
      
      // Вставка 1000 записей
      for (int i = 0; i < 1000; i++) {
        final thermalData = ThermalData(
          id: i.toString(),
          latitude: 55.7558 + i * 0.001,
          longitude: 37.6176 + i * 0.001,
          temperature: 20.0 + i * 0.01,
          timestamp: DateTime.now(),
          imagePath: '/path/to/image$i.jpg',
          zone: TemperatureZone.normal,
          verificationStatus: VerificationStatus.pending,
        );
        
        await databaseService.insertThermalData(thermalData);
      }
      
      stopwatch.stop();
      
      // Проверка, что вставка заняла менее 5 секунд
      expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      
      await databaseService.close();
    });
    
    test('Thermal analysis performance', () async {
      final analysisService = ThermalAnalysisService();
      final stopwatch = Stopwatch()..start();
      
      // Создание тестового файла
      final testFile = File('test_thermal.jpg');
      await testFile.writeAsBytes(List.generate(100000, (i) => i % 256));
      
      try {
        final result = await analysisService.analyzeRjpegFile(testFile.path);
        
        stopwatch.stop();
        
        // Проверка, что анализ занял менее 2 секунд
        expect(stopwatch.elapsedMilliseconds, lessThan(2000));
        expect(result.success, true);
      } finally {
        if (await testFile.exists()) {
          await testFile.delete();
        }
      }
    });
    
    test('Data processing performance', () {
      final stopwatch = Stopwatch()..start();
      
      // Создание тестовых данных
      final thermalData = List.generate(10000, (i) {
        return ThermalData(
          id: i.toString(),
          latitude: 55.7558 + i * 0.001,
          longitude: 37.6176 + i * 0.001,
          temperature: 20.0 + i * 0.01,
          timestamp: DateTime.now(),
          imagePath: '/path/to/image$i.jpg',
          zone: TemperatureZone.values[i % TemperatureZone.values.length],
          verificationStatus: VerificationStatus.pending,
        );
      });
      
      // Обработка данных
      final grouped = DataUtils.groupByTemperatureZone(thermalData);
      final stats = DataUtils.calculateThermalStatistics(thermalData);
      final sorted = DataUtils.sortByPriority(thermalData);
      
      stopwatch.stop();
      
      // Проверка, что обработка заняла менее 1 секунды
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      expect(grouped.length, greaterThan(0));
      expect(stats['count'], 10000);
      expect(sorted.length, 10000);
    });
  });
}
```

## Моки и заглушки

### MockDatabaseService

```dart
import 'package:povelika/services/database_service.dart';
import 'package:povelika/models/thermal_data.dart';
import 'package:povelika/models/verification_record.dart';
import 'package:povelika/models/treatment_plan.dart';

class MockDatabaseService implements DatabaseService {
  final List<ThermalData> _thermalData = [];
  final List<VerificationRecord> _verificationRecords = [];
  final List<TreatmentPlan> _treatmentPlans = [];
  
  @override
  Future<String> insertThermalData(ThermalData data) async {
    _thermalData.add(data);
    return data.id;
  }
  
  @override
  Future<List<ThermalData>> getAllThermalData() async {
    return List.from(_thermalData);
  }
  
  @override
  Future<ThermalData?> getThermalDataById(String id) async {
    try {
      return _thermalData.firstWhere((data) => data.id == id);
    } catch (e) {
      return null;
    }
  }
  
  @override
  Future<List<ThermalData>> getThermalDataByZone(TemperatureZone zone) async {
    return _thermalData.where((data) => data.zone == zone).toList();
  }
  
  @override
  Future<int> updateThermalData(ThermalData data) async {
    final index = _thermalData.indexWhere((d) => d.id == data.id);
    if (index != -1) {
      _thermalData[index] = data;
      return 1;
    }
    return 0;
  }
  
  @override
  Future<int> deleteThermalData(String id) async {
    final index = _thermalData.indexWhere((data) => data.id == id);
    if (index != -1) {
      _thermalData.removeAt(index);
      return 1;
    }
    return 0;
  }
  
  @override
  Future<String> insertVerificationRecord(VerificationRecord record) async {
    _verificationRecords.add(record);
    return record.id;
  }
  
  @override
  Future<List<VerificationRecord>> getVerificationRecordsByThermalDataId(String thermalDataId) async {
    return _verificationRecords.where((record) => record.thermalDataId == thermalDataId).toList();
  }
  
  @override
  Future<String> insertTreatmentPlan(TreatmentPlan plan) async {
    _treatmentPlans.add(plan);
    return plan.id;
  }
  
  @override
  Future<List<TreatmentPlan>> getAllTreatmentPlans() async {
    return List.from(_treatmentPlans);
  }
  
  @override
  Future<List<TreatmentZone>> getTreatmentZonesByPlanId(String planId) async {
    final plan = _treatmentPlans.firstWhere((p) => p.id == planId);
    return plan.zones;
  }
  
  @override
  Future<int> updateTreatmentPlan(TreatmentPlan plan) async {
    final index = _treatmentPlans.indexWhere((p) => p.id == plan.id);
    if (index != -1) {
      _treatmentPlans[index] = plan;
      return 1;
    }
    return 0;
  }
  
  @override
  Future<int> deleteTreatmentPlan(String id) async {
    final index = _treatmentPlans.indexWhere((plan) => plan.id == id);
    if (index != -1) {
      _treatmentPlans.removeAt(index);
      return 1;
    }
    return 0;
  }
  
  @override
  Future<Map<String, int>> getThermalDataStatistics() async {
    final stats = <String, int>{};
    for (final data in _thermalData) {
      stats[data.zone.name] = (stats[data.zone.name] ?? 0) + 1;
    }
    return stats;
  }
  
  @override
  Future<Map<String, int>> getVerificationStatistics() async {
    final stats = <String, int>{};
    for (final record in _verificationRecords) {
      stats[record.result.name] = (stats[record.result.name] ?? 0) + 1;
    }
    return stats;
  }
  
  @override
  Future<void> close() async {
    // Ничего не делаем в моке
  }
}
```

## Запуск тестов

### Команды

```bash
# Все тесты
flutter test

# Unit тесты
flutter test test/unit/

# Widget тесты
flutter test test/widget/

# Integration тесты
flutter test integration_test/

# Тесты с покрытием
flutter test --coverage

# Тесты производительности
flutter test test/performance/

# Конкретный тест
flutter test test/unit/models/thermal_data_test.dart

# Тесты с детальным выводом
flutter test --verbose

# Тесты с повторным запуском
flutter test --repeat=3
```

### CI/CD

```yaml
name: Tests

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.8.1'
        
    - name: Install dependencies
      run: flutter pub get
      
    - name: Generate code
      run: flutter packages pub run build_runner build
      
    - name: Run tests
      run: flutter test --coverage
      
    - name: Upload coverage
      uses: codecov/codecov-action@v3
      with:
        file: coverage/lcov.info
```

## Лучшие практики

### 1. Именование тестов

```dart
// Хорошо
test('should return correct distance when given valid coordinates', () {
  // тест
});

// Плохо
test('test1', () {
  // тест
});
```

### 2. Группировка тестов

```dart
group('ThermalData', () {
  group('fromJson', () {
    test('should create object from valid JSON', () {
      // тест
    });
    
    test('should handle missing fields', () {
      // тест
    });
  });
  
  group('toJson', () {
    test('should convert object to JSON', () {
      // тест
    });
  });
});
```

### 3. Использование setUp и tearDown

```dart
group('DatabaseService', () {
  late DatabaseService databaseService;
  
  setUp(() {
    databaseService = DatabaseService();
  });
  
  tearDown(() async {
    await databaseService.close();
  });
  
  test('should insert data', () async {
    // тест
  });
});
```

### 4. Тестирование исключений

```dart
test('should throw exception when file not found', () async {
  expect(
    () async => await analysisService.analyzeRjpegFile('/nonexistent/file.jpg'),
    throwsA(isA<FileSystemException>()),
  );
});
```

### 5. Использование моков

```dart
test('should use mock service', () {
  final mockService = MockDatabaseService();
  // тест с моком
});
```

## Заключение

Тестирование Povelika обеспечивает:

- **Качество кода**: Проверка корректности работы
- **Регрессии**: Предотвращение поломок при изменениях
- **Документация**: Тесты как примеры использования
- **Уверенность**: Безопасность внесения изменений

Следуйте руководству для создания качественных тестов и поддержания высокого уровня качества кода.

---

**Povelika** - Точное земледелие с тепловизионным анализом 🚁🌱

*Версия тестирования: 1.0.0*  
*Дата: 17 сентября 2024*
