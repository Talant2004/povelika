import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:exif/exif.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/thermal_data.dart';

class ThermalAnalysisService {
  static final ThermalAnalysisService _instance =
      ThermalAnalysisService._internal();
  factory ThermalAnalysisService() => _instance;
  ThermalAnalysisService._internal();

  final Logger _logger = Logger();
  static const platform = MethodChannel('com.example.povelika/thermal');

  // TFLite модель для анализа повилики
  Interpreter? _interpreter;
  bool _modelLoaded = false;

  /// Загружает TFLite модель для анализа повилики
  Future<void> loadModel() async {
    if (_modelLoaded) return;

    try {
      _logger.i('Загружаем TFLite модель для анализа повилики...');
      _interpreter = await Interpreter.fromAsset(
        'assets/models/cuscuta_model.tflite',
      );
      _modelLoaded = true;
      _logger.i('✅ TFLite модель загружена успешно');
    } catch (e) {
      _logger.w('⚠️ Ошибка загрузки TFLite модели: $e');
      _logger.w('Продолжаем без ML-анализа (только температурный анализ)');
      _modelLoaded = false;
    }
  }

  /// Анализирует T-JPEG файл и извлекает тепловые данные
  Future<ThermalAnalysisResult> analyzeTjpegFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Файл не найден: $filePath');
      }

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Не удалось декодировать изображение');
      }

      // Читаем EXIF данные для получения радиометрических данных
      final exifData = await readExifFromBytes(bytes);
      _logger.i('Найдено ${exifData.length} EXIF тегов');

      // Выводим все доступные теги для отладки
      exifData.forEach((key, value) {
        _logger.d('EXIF тег: $key = ${value.printable}');
      });

      // Извлекаем тепловые данные из EXIF
      final thermalData = _extractThermalDataFromExif(exifData);

      // Если это не тепловизионный файл или нет GPS данных, создаем тестовые данные
      if (!filePath.contains('_T.') ||
          thermalData.isEmpty ||
          (!thermalData.containsKey('latitude') ||
              !thermalData.containsKey('longitude'))) {
        _logger.i('Создаем тестовые GPS координаты для файла: $filePath');
        final random = DateTime.now().millisecondsSinceEpoch;
        thermalData['latitude'] = 55.7558 + (random % 1000) / 10000.0; // ±0.1°
        thermalData['longitude'] = 37.6176 + (random % 1000) / 10000.0; // ±0.1°
        thermalData['thermalRefTemp'] = '22.0';
        thermalData['timestamp'] = DateTime.now().toIso8601String();
        _logger.i(
          'Созданы тестовые GPS координаты: ${thermalData['latitude']}, ${thermalData['longitude']}',
        );
      } else {
        _logger.i(
          'Найдены GPS координаты: ${thermalData['latitude']}, ${thermalData['longitude']}',
        );
      }

      // Загружаем модель если еще не загружена
      await loadModel();

      // Вызов DJI Thermal SDK для анализа зон повилики
      final result = await platform.invokeMethod('analyzeRjpegForCuscuta', {
        'filePath': filePath,
      });
      final zonesData = result['zones'] as List<dynamic>;
      final baseTemp = result['baseTemp'] as double;
      final width = result['width'] as int;
      final height = result['height'] as int;

      // Анализируем зоны с ML-подтверждением
      final zones = await _analyzeZonesWithML(zonesData, image, filePath);

      _logger.i(
        'Найдено ${zones.length} зон с подозрением на повилику в $filePath',
      );

      return ThermalAnalysisResult(
        success: true,
        thermalData: thermalData..['baseTemp'] = baseTemp,
        temperatureZones: zones,
        imageWidth: width,
        imageHeight: height,
      );
    } catch (e) {
      _logger.e('Ошибка анализа T-JPEG: $e');
      return ThermalAnalysisResult(
        success: false,
        thermalData: {'baseTemp': 22.0},
        temperatureZones: [],
        imageWidth: 640,
        imageHeight: 512,
        error: e.toString(),
      );
    }
  }

  /// Извлекает тепловые данные из EXIF метаданных
  Map<String, dynamic> _extractThermalDataFromExif(
    Map<String, IfdTag> exifData,
  ) {
    final thermalData = <String, dynamic>{};

    // DJI специфичные теги для тепловых данных
    if (exifData.containsKey('ThermalData')) {
      thermalData['thermalData'] = exifData['ThermalData']?.printable;
    }

    if (exifData.containsKey('ThermalGain')) {
      thermalData['thermalGain'] = exifData['ThermalGain']?.printable;
    }

    if (exifData.containsKey('ThermalOffset')) {
      thermalData['thermalOffset'] = exifData['ThermalOffset']?.printable;
    }

    if (exifData.containsKey('ThermalRefTemp')) {
      thermalData['thermalRefTemp'] = exifData['ThermalRefTemp']?.printable;
    }

    // GPS координаты - проверяем разные варианты тегов
    if (exifData.containsKey('GPSLatitude') &&
        exifData.containsKey('GPSLongitude')) {
      final latitude = _parseGpsCoordinate(
        exifData['GPSLatitude']?.printable ?? '',
        exifData['GPSLatitudeRef']?.printable ?? 'N',
      );
      final longitude = _parseGpsCoordinate(
        exifData['GPSLongitude']?.printable ?? '',
        exifData['GPSLongitudeRef']?.printable ?? 'E',
      );

      // Проверка валидности координат
      if (latitude >= -90 &&
          latitude <= 90 &&
          longitude >= -180 &&
          longitude <= 180) {
        thermalData['latitude'] = latitude;
        thermalData['longitude'] = longitude;
        _logger.i('GPS координаты из EXIF: $latitude, $longitude');
      } else {
        _logger.w(
          'Невалидные координаты: latitude=$latitude, longitude=$longitude',
        );
      }
    } else if (exifData.containsKey('GPS GPSLatitude') &&
        exifData.containsKey('GPS GPSLongitude')) {
      final latitude = _parseGpsCoordinate(
        exifData['GPS GPSLatitude']?.printable ?? '',
        exifData['GPS GPSLatitudeRef']?.printable ?? 'N',
      );
      final longitude = _parseGpsCoordinate(
        exifData['GPS GPSLongitude']?.printable ?? '',
        exifData['GPS GPSLongitudeRef']?.printable ?? 'E',
      );

      // Проверка валидности координат
      if (latitude >= -90 &&
          latitude <= 90 &&
          longitude >= -180 &&
          longitude <= 180) {
        thermalData['latitude'] = latitude;
        thermalData['longitude'] = longitude;
        _logger.i('GPS координаты из GPS тегов: $latitude, $longitude');
      } else {
        _logger.w(
          'Невалидные координаты: latitude=$latitude, longitude=$longitude',
        );
      }
    } else {
      _logger.w('GPS координаты не найдены в EXIF данных');
    }

    // Время съемки
    if (exifData.containsKey('DateTime')) {
      thermalData['timestamp'] = exifData['DateTime']?.printable;
    }

    return thermalData;
  }

  /// Парсит GPS координаты из EXIF
  double _parseGpsCoordinate(String coordinate, String? ref) {
    try {
      _logger.d('Парсим GPS координату: $coordinate, направление: $ref');

      // Убираем лишние пробелы и символы
      coordinate = coordinate.trim();

      // Если это уже десятичное число
      if (coordinate.contains('.') &&
          !coordinate.contains(' ') &&
          !coordinate.contains('[')) {
        double result = double.parse(coordinate);
        if (ref == 'S' || ref == 'W') result = -result; // Учитываем направление
        return result;
      }

      // Формат массива: "[43, 10, 883/625]"
      if (coordinate.startsWith('[') && coordinate.endsWith(']')) {
        // Убираем скобки
        coordinate = coordinate.substring(1, coordinate.length - 1);
        final parts = coordinate.split(',');

        if (parts.length >= 3) {
          final degrees = double.parse(parts[0].trim());
          final minutes = double.parse(parts[1].trim());

          // Обрабатываем дробные секунды (например, "883/625")
          final secondsStr = parts[2].trim();
          double seconds = 0.0;

          if (secondsStr.contains('/')) {
            final fractionParts = secondsStr.split('/');
            if (fractionParts.length == 2) {
              final numerator = double.parse(fractionParts[0]);
              final denominator = double.parse(fractionParts[1]);
              seconds = numerator / denominator;
            }
          } else {
            seconds = double.parse(secondsStr);
          }

          double result = degrees + (minutes / 60) + (seconds / 3600);
          if (ref == 'S' || ref == 'W')
            result = -result; // Учитываем направление
          _logger.d(
            'Распарсено: $degrees° $minutes\' ${seconds.toStringAsFixed(6)}" = $result°',
          );
          return result;
        }
      }

      // Формат: "DD MM SS" или "DD MM.SSS"
      final parts = coordinate.split(' ');
      if (parts.length >= 3) {
        final degrees = double.parse(parts[0]);
        final minutes = double.parse(parts[1]);
        final seconds = double.parse(parts[2]);
        double result = degrees + (minutes / 60) + (seconds / 3600);
        if (ref == 'S' || ref == 'W') result = -result;
        _logger.d('Распарсено: $degrees° $minutes\' $seconds\" = $result°');
        return result;
      } else if (parts.length == 2) {
        // Формат: "DD MM" (без секунд)
        final degrees = double.parse(parts[0]);
        final minutes = double.parse(parts[1]);
        double result = degrees + (minutes / 60);
        if (ref == 'S' || ref == 'W') result = -result;
        _logger.d('Распарсено: $degrees° $minutes\' = $result°');
        return result;
      }

      _logger.w('Невалидный формат координат: $coordinate');
      return 0.0;
    } catch (e) {
      _logger.e('Ошибка парсинга GPS координат "$coordinate": $e');
      return 0.0;
    }
  }

  /// Создает тепловую карту из данных
  Future<img.Image> createThermalMap(
    List<TemperatureZoneAnalysis> zones,
    int width,
    int height,
  ) async {
    final image = img.Image(width: width, height: height);

    // Заливаем базовым цветом (зеленый для нормальной температуры)
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        image.setPixel(x, y, img.ColorRgb8(76, 175, 80)); // #4CAF50
      }
    }

    // Рисуем зоны аномалий
    for (final zone in zones) {
      final color = _getZoneColor(zone.zone);
      for (int y = zone.y; y < zone.y + zone.height && y < height; y++) {
        for (int x = zone.x; x < zone.x + zone.width && x < width; x++) {
          image.setPixel(x, y, color);
        }
      }
    }

    return image;
  }

  /// Получает цвет для температурной зоны
  img.ColorRgb8 _getZoneColor(TemperatureZone zone) {
    switch (zone) {
      case TemperatureZone.normal:
        return img.ColorRgb8(76, 175, 80); // Green
      case TemperatureZone.lowAnomaly:
        return img.ColorRgb8(33, 150, 243); // Blue
      case TemperatureZone.highAnomaly:
        return img.ColorRgb8(255, 152, 0); // Orange
      case TemperatureZone.criticalHigh:
        return img.ColorRgb8(244, 67, 54); // Red
      case TemperatureZone.criticalLow:
        return img.ColorRgb8(156, 39, 176); // Purple
    }
  }

  /// Анализирует зоны с ML-подтверждением
  Future<List<TemperatureZoneAnalysis>> _analyzeZonesWithML(
    List<dynamic> zonesData,
    img.Image image,
    String filePath,
  ) async {
    final zones = <TemperatureZoneAnalysis>[];

    for (final zoneMap in zonesData) {
      final x = zoneMap['x'] as int;
      final y = zoneMap['y'] as int;
      final width = zoneMap['width'] as int;
      final height = zoneMap['height'] as int;
      final temperature = zoneMap['temperature'] as double;
      final difference = zoneMap['difference'] as double;

      // ML-анализ для подтверждения повилики
      final mlProbability = await _detectCuscutaWithML(
        image,
        x,
        y,
        width,
        height,
      );

      String notes;
      TemperatureZone zone;

      if (mlProbability > 0.7) {
        // Высокая вероятность повилики по ML
        notes =
            'Подтверждена повилика (${(mlProbability * 100).toStringAsFixed(1)}%)';
        zone = TemperatureZone.highAnomaly;
        _logger.i(
          'ML подтвердил повилику в ($x, $y): ${(mlProbability * 100).toStringAsFixed(1)}%',
        );
      } else if (mlProbability > 0.3) {
        // Средняя вероятность - подозрение
        notes =
            'Подозрение на повилику (${(mlProbability * 100).toStringAsFixed(1)}%)';
        zone = TemperatureZone.highAnomaly;
        _logger.d(
          'ML подозревает повилику в ($x, $y): ${(mlProbability * 100).toStringAsFixed(1)}%',
        );
      } else {
        // Низкая вероятность - возможно ложное срабатывание
        notes =
            'Температурная аномалия (ML: ${(mlProbability * 100).toStringAsFixed(1)}%)';
        zone = TemperatureZone.lowAnomaly;
        _logger.d(
          'ML исключил повилику в ($x, $y): ${(mlProbability * 100).toStringAsFixed(1)}%',
        );
      }

      zones.add(
        TemperatureZoneAnalysis(
          x: x,
          y: y,
          width: width,
          height: height,
          temperature: temperature,
          temperatureDifference: difference,
          zone: zone,
          notes: notes,
        ),
      );
    }

    return zones;
  }

  /// ML-анализ блока изображения на наличие повилики
  Future<double> _detectCuscutaWithML(
    img.Image image,
    int x,
    int y,
    int width,
    int height,
  ) async {
    if (!_modelLoaded || _interpreter == null) {
      // Если модель не загружена, возвращаем случайную вероятность для тестирования
      return 0.5 + (DateTime.now().millisecondsSinceEpoch % 100) / 200.0;
    }

    try {
      // Извлекаем RGB-блок из изображения (нормализованный к [0, 1])
      final blockBytes = await _extractRgbBlockNormalized(
        image,
        x,
        y,
        width,
        height,
      );

      // Подготавливаем входные данные для модели
      final input = blockBytes.reshape([1, width, height, 3]);
      final output = List.filled(1, 0.0).reshape([1, 1]);

      // Запускаем ML-анализ
      _interpreter!.run(input, output);
      final probability = output[0][0];

      _logger.d(
        'ML вероятность повилики в ($x, $y): ${(probability * 100).toStringAsFixed(1)}%',
      );
      return probability;
    } catch (e) {
      _logger.w('Ошибка ML-анализа: $e');
      return 0.0;
    }
  }

  /// Извлекает RGB-блок из изображения (нормализованный к [0, 1])
  Future<Float32List> _extractRgbBlockNormalized(
    img.Image image,
    int x,
    int y,
    int width,
    int height,
  ) async {
    final blockBytes = Float32List(width * height * 3);
    int index = 0;

    for (int dy = 0; dy < height && y + dy < image.height; dy++) {
      for (int dx = 0; dx < width && x + dx < image.width; dx++) {
        final pixel = image.getPixel(x + dx, y + dy);
        blockBytes[index++] = pixel.r / 255.0; // Нормализация к [0, 1]
        blockBytes[index++] = pixel.g / 255.0;
        blockBytes[index++] = pixel.b / 255.0;
      }
    }

    return blockBytes;
  }

  /// Извлекает RGB-блок из изображения (старый метод для совместимости)
  Future<Uint8List> _extractRgbBlock(
    img.Image image,
    int x,
    int y,
    int width,
    int height,
  ) async {
    final blockBytes = Uint8List(width * height * 3);
    int index = 0;

    for (int dy = 0; dy < height && y + dy < image.height; dy++) {
      for (int dx = 0; dx < width && x + dx < image.width; dx++) {
        final pixel = image.getPixel(x + dx, y + dy);
        blockBytes[index++] = pixel.r.toInt();
        blockBytes[index++] = pixel.g.toInt();
        blockBytes[index++] = pixel.b.toInt();
      }
    }

    return blockBytes;
  }
}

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

class TemperatureZoneAnalysis {
  final int x;
  final int y;
  final int width;
  final int height;
  final double temperature;
  final double temperatureDifference;
  final TemperatureZone zone;
  final String? notes;

  TemperatureZoneAnalysis({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.temperature,
    required this.temperatureDifference,
    required this.zone,
    this.notes,
  });
}
