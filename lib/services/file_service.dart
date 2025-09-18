import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:exif/exif.dart';
import '../models/thermal_data.dart';
import '../services/thermal_analysis_service.dart';
import '../services/gps_calculation_service.dart';

class FileService {
  static final FileService _instance = FileService._internal();
  factory FileService() => _instance;
  FileService._internal();

  final ThermalAnalysisService _thermalAnalysisService =
      ThermalAnalysisService();
  final GpsCalculationService _gpsCalculationService = GpsCalculationService();

  /// Получает путь к директории для сохранения файлов
  Future<String> getDocumentsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  /// Получает путь к директории для временных файлов
  Future<String> getTemporaryDirectoryPath() async {
    final directory = await getTemporaryDirectory();
    return directory.path;
  }

  /// Создает директорию для тепловых данных
  Future<String> createThermalDataDirectory() async {
    final documentsDir = await getDocumentsDirectory();
    final thermalDir = Directory('$documentsDir/thermal_data');

    if (!await thermalDir.exists()) {
      await thermalDir.create(recursive: true);
    }

    return thermalDir.path;
  }

  /// Создает директорию для фотографий верификации
  Future<String> createVerificationPhotosDirectory() async {
    final documentsDir = await getDocumentsDirectory();
    final photosDir = Directory('$documentsDir/verification_photos');

    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    return photosDir.path;
  }

  /// Выбирает файлы с устройства
  Future<List<String>?> pickFiles({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );

      if (result != null) {
        return result.files.map((file) => file.path!).toList();
      }
    } catch (e) {
      print('Ошибка выбора файлов: $e');
    }

    return null;
  }

  /// Выбирает T-JPEG файлы с устройства
  Future<List<String>?> pickTjpegFiles({bool allowMultiple = true}) async {
    return await pickFiles(
      allowedExtensions: ['jpg', 'jpeg'],
      allowMultiple: allowMultiple,
    );
  }

  /// Импортирует T-JPEG файлы и создает ThermalData только для зон повилики
  Future<List<ThermalData>> importTjpegFiles(List<String> filePaths) async {
    final thermalDataList = <ThermalData>[];
    final existingData = <String, ThermalData>{}; // Для проверки дублирования

    for (final filePath in filePaths) {
      try {
        print('Анализируем файл: $filePath');
        final analysisResult = await _thermalAnalysisService.analyzeTjpegFile(
          filePath,
        );

        if (analysisResult.success && analysisResult.temperatureZones != null) {
          final zones = analysisResult.temperatureZones!;
          final thermalData = analysisResult.thermalData!;
          final centerLat = thermalData['latitude'] as double? ?? 0.0;
          final centerLon = thermalData['longitude'] as double? ?? 0.0;
          final altitude = thermalData['altitude'] as double? ?? 100.0;

          // Фильтруем только зоны повилики
          final cuscutaZones = zones
              .where((zone) => zone.zone == TemperatureZone.highAnomaly)
              .toList();

          if (cuscutaZones.isNotEmpty && centerLat != 0.0 && centerLon != 0.0) {
            // Рассчитываем GPS координаты для каждой зоны
            final zonesWithGps = _gpsCalculationService.calculateZonesGps(
              filePath: filePath,
              centerLat: centerLat,
              centerLon: centerLon,
              altitude: altitude,
              zones: cuscutaZones,
            );

            // Проверяем на дублирование перед добавлением
            for (final zoneData in zonesWithGps) {
              final duplicateKey =
                  '${zoneData.latitude.toStringAsFixed(6)}_${zoneData.longitude.toStringAsFixed(6)}_${zoneData.temperature.toStringAsFixed(1)}';

              if (existingData.containsKey(duplicateKey)) {
                print('⚠️ Пропускаем дублированную зону: $duplicateKey');
                continue;
              }

              thermalDataList.add(zoneData);
              existingData[duplicateKey] = zoneData;
            }

            print(
              'Добавлено ${zonesWithGps.length} зон повилики с GPS для $filePath',
            );
            print('Центр фото: $centerLat, $centerLon, высота: ${altitude}m');
          } else if (centerLat == 0.0 || centerLon == 0.0) {
            print('GPS координаты не найдены для $filePath, пропускаем');
          } else {
            print('Зоны повилики не найдены в $filePath');
          }
        } else {
          print('Не удалось проанализировать файл: $filePath');
        }
      } catch (e) {
        print('Ошибка анализа файла $filePath: $e');
      }
    }

    print('Импортировано ${thermalDataList.length} записей повилики');
    return thermalDataList;
  }

  /// Сохраняет файл в указанную директорию
  Future<String?> saveFile(
    String sourcePath,
    String targetDirectory,
    String fileName,
  ) async {
    try {
      final sourceFile = File(sourcePath);
      final targetFile = File('$targetDirectory/$fileName');

      await sourceFile.copy(targetFile.path);
      return targetFile.path;
    } catch (e) {
      print('Ошибка сохранения файла: $e');
      return null;
    }
  }

  /// Копирует файл
  Future<String?> copyFile(String sourcePath, String targetPath) async {
    try {
      final sourceFile = File(sourcePath);
      final targetFile = File(targetPath);

      await sourceFile.copy(targetFile.path);
      return targetFile.path;
    } catch (e) {
      print('Ошибка копирования файла: $e');
      return null;
    }
  }

  /// Удаляет файл
  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Ошибка удаления файла: $e');
      return false;
    }
  }

  /// Проверяет существование файла
  Future<bool> fileExists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }

  /// Получает размер файла
  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      return await file.length();
    } catch (e) {
      print('Ошибка получения размера файла: $e');
      return 0;
    }
  }

  /// Читает EXIF данные из файла
  Future<Map<String, IfdTag>> readExifData(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      return await readExifFromBytes(bytes);
    } catch (e) {
      print('Ошибка чтения EXIF данных: $e');
      return {};
    }
  }

  /// Создает резервную копию базы данных
  Future<String?> createDatabaseBackup() async {
    try {
      final documentsDir = await getDocumentsDirectory();
      final backupDir = Directory('$documentsDir/backups');

      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupPath = '$backupDir/povelika_backup_$timestamp.db';

      // В реальном приложении здесь будет копирование SQLite файла
      return backupPath;
    } catch (e) {
      print('Ошибка создания резервной копии: $e');
      return null;
    }
  }

  /// Очищает временные файлы
  Future<void> cleanupTempFiles() async {
    try {
      final tempDir = await getTemporaryDirectoryPath();
      final directory = Directory(tempDir);

      if (await directory.exists()) {
        await for (final entity in directory.list()) {
          if (entity is File) {
            final age = DateTime.now().difference(await entity.lastModified());
            if (age.inDays > 7) {
              // Удаляем файлы старше 7 дней
              await entity.delete();
            }
          }
        }
      }
    } catch (e) {
      print('Ошибка очистки временных файлов: $e');
    }
  }

  /// Получает список файлов в директории
  Future<List<FileSystemEntity>> listFiles(String directoryPath) async {
    try {
      final directory = Directory(directoryPath);
      if (await directory.exists()) {
        return await directory.list().toList();
      }
      return [];
    } catch (e) {
      print('Ошибка получения списка файлов: $e');
      return [];
    }
  }

  /// Создает директорию
  Future<bool> createDirectory(String path) async {
    try {
      final directory = Directory(path);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
        return true;
      }
      return false;
    } catch (e) {
      print('Ошибка создания директории: $e');
      return false;
    }
  }
}
