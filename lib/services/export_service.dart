import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/thermal_data.dart';

class ExportService {
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();

  Future<String> exportToCsv(List<ThermalData> data) async {
    final buffer = StringBuffer();
    buffer.writeln(
      'ID,Широта,Долгота,Температура,Разница_температуры,X,Y,Ширина,Высота,Зона,Статус,Заметки,Время_создания,Путь_RJPG',
    );

    for (final item in data) {
      buffer.writeln(
        [
          item.id,
          item.latitude.toStringAsFixed(6),
          item.longitude.toStringAsFixed(6),
          item.temperature.toStringAsFixed(2),
          item.temperatureDifference?.toStringAsFixed(2) ?? '',
          item.x?.toString() ?? '',
          item.y?.toString() ?? '',
          item.width?.toString() ?? '',
          item.height?.toString() ?? '',
          item.zone.displayName,
          item.verificationStatus.displayName,
          '"${item.notes?.replaceAll('"', '""') ?? ''}"',
          item.timestamp.toIso8601String(),
          item.rjpegPath ?? '',
        ].join(','),
      );
    }

    return buffer.toString();
  }

  Future<String> exportToJson(List<ThermalData> data) async {
    final jsonData = {
      'export_info': {
        'created_at': DateTime.now().toIso8601String(),
        'total_points': data.length,
        'app_version': '1.0.0',
        'description': 'Экспорт данных повилики из приложения Povelika',
      },
      'thermal_data': data.map((item) => item.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(jsonData);
  }

  Future<String> exportToKml(List<ThermalData> data) async {
    final buffer = StringBuffer();

    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln('<kml xmlns="http://www.opengis.net/kml/2.2">');
    buffer.writeln('<Document>');
    buffer.writeln('<name>Точки повилики - Povelika</name>');
    buffer.writeln(
      '<description>Экспорт данных о зонах подозрения на повилику</description>',
    );

    for (final item in data) {
      final tempDiff = item.temperatureDifference?.toStringAsFixed(1) ?? 'N/A';

      buffer.writeln('<Placemark>');
      buffer.writeln('<name>${item.id}</name>');
      buffer.writeln('<description>');
      buffer.writeln(
        'Температура: ${item.temperature.toStringAsFixed(1)}°C\\n',
      );
      buffer.writeln('Разница: ${tempDiff}°C\\n');
      buffer.writeln('Позиция: x=${item.x}, y=${item.y}\\n');
      buffer.writeln('Размер: ${item.width}x${item.height}\\n');
      buffer.writeln('Статус: ${item.verificationStatus.displayName}\\n');
      if (item.notes?.isNotEmpty == true) {
        buffer.writeln('Заметки: ${item.notes}\\n');
      }
      buffer.writeln('Время: ${item.timestamp.toString()}');
      buffer.writeln('</description>');
      buffer.writeln('<Point>');
      buffer.writeln(
        '<coordinates>${item.longitude},${item.latitude},0</coordinates>',
      );
      buffer.writeln('</Point>');
      buffer.writeln('</Placemark>');
    }

    buffer.writeln('</Document>');
    buffer.writeln('</kml>');

    return buffer.toString();
  }

  Future<void> exportAndShare(
    List<ThermalData> data,
    ExportFormat format,
  ) async {
    try {
      String content;
      String fileName;
      String mimeType;

      switch (format) {
        case ExportFormat.csv:
          content = await exportToCsv(data);
          fileName = 'povelika_points_${_getTimestamp()}.csv';
          mimeType = 'text/csv';
          break;
        case ExportFormat.json:
          content = await exportToJson(data);
          fileName = 'povelika_points_${_getTimestamp()}.json';
          mimeType = 'application/json';
          break;
        case ExportFormat.kml:
          content = await exportToKml(data);
          fileName = 'povelika_points_${_getTimestamp()}.kml';
          mimeType = 'application/vnd.google-earth.kml+xml';
          break;
      }

      // Создаем файл во временной папке для лучшей совместимости
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsString(content, encoding: utf8);
      final filePath = file.path;

      print('Файл создан: $filePath');
      print('Размер файла: ${await file.length()} байт');

      // Попробуем несколько способов экспорта
      bool success = false;
      String lastError = '';

      // Способ 1: ShareXFiles с MIME типом и дополнительными параметрами
      try {
        print('Пробуем способ 1: ShareXFiles с MIME типом');
        await Share.shareXFiles(
          [XFile(filePath, mimeType: mimeType)],
          text: 'Экспорт точек повилики из приложения Povelika\n\nФайл: $fileName\nТочек: ${data.length}',
          subject: 'Точки повилики - ${data.length} зон',
        );
        success = true;
        print('Способ 1 успешен');
      } catch (e) {
        lastError = e.toString();
        print('Способ 1 не сработал: $e');
      }

      // Способ 2: ShareXFiles без MIME типа
      if (!success) {
        try {
          print('Пробуем способ 2: ShareXFiles без MIME типа');
          await Share.shareXFiles(
            [XFile(filePath)],
            text: 'Экспорт точек повилики из приложения Povelika\n\nФайл: $fileName\nТочек: ${data.length}',
            subject: 'Точки повилики - ${data.length} зон',
          );
          success = true;
          print('Способ 2 успешен');
        } catch (e) {
          lastError = e.toString();
          print('Способ 2 не сработал: $e');
        }
      }

      // Способ 3: Простой Share с текстом (для небольших данных)
      if (!success && content.length < 50000) { // Ограничиваем размер текста
        try {
          print('Пробуем способ 3: Share с текстом');
          await Share.share(
            'Экспорт точек повилики из приложения Povelika\n\nФайл: $fileName\nТочек: ${data.length}\n\nДанные:\n$content',
            subject: 'Точки повилики - ${data.length} зон',
          );
          success = true;
          print('Способ 3 успешен');
        } catch (e) {
          lastError = e.toString();
          print('Способ 3 не сработал: $e');
        }
      }

      // Способ 4: ShareXFiles только с файлом (минимальный подход)
      if (!success) {
        try {
          print('Пробуем способ 4: ShareXFiles только с файлом');
          await Share.shareXFiles([XFile(filePath)]);
          success = true;
          print('Способ 4 успешен');
        } catch (e) {
          lastError = e.toString();
          print('Способ 4 не сработал: $e');
        }
      }

      if (!success) {
        // Показываем пользователю подробную информацию об ошибке
        String errorMessage = 'Не удалось поделиться файлом.\n\n';
        errorMessage += 'Попробовано 4 способа экспорта:\n';
        errorMessage += '1. Поделиться файлом с MIME типом\n';
        errorMessage += '2. Поделиться файлом без MIME типа\n';
        errorMessage += '3. Поделиться текстом\n';
        errorMessage += '4. Поделиться только файлом\n\n';
        errorMessage += 'Последняя ошибка: $lastError\n\n';
        errorMessage += 'Файл сохранен по пути: $filePath\n';
        errorMessage += 'Размер файла: ${await file.length()} байт\n';
        errorMessage += 'Попробуйте скопировать файл вручную или используйте "Сохранить файл"';

        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Общая ошибка экспорта: $e');
      throw Exception('Ошибка экспорта: $e');
    }
  }

  /// Альтернативный метод экспорта - сохраняет файл в папку Документы
  Future<String> exportToFile(
    List<ThermalData> data,
    ExportFormat format,
  ) async {
    try {
      String content;
      String fileName;

      switch (format) {
        case ExportFormat.csv:
          content = await exportToCsv(data);
          fileName = 'povelika_points_${_getTimestamp()}.csv';
          break;
        case ExportFormat.json:
          content = await exportToJson(data);
          fileName = 'povelika_points_${_getTimestamp()}.json';
          break;
        case ExportFormat.kml:
          content = await exportToKml(data);
          fileName = 'povelika_points_${_getTimestamp()}.kml';
          break;
      }

      // Пытаемся сохранить в папку Документы
      try {
        final documentsDir = await getApplicationDocumentsDirectory();
        final file = File('${documentsDir.path}/$fileName');
        await file.writeAsString(content, encoding: utf8);
        return file.path;
      } catch (e) {
        // Если не получается, сохраняем во временную папку
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsString(content, encoding: utf8);
        return file.path;
      }
    } catch (e) {
      throw Exception('Ошибка сохранения файла: $e');
    }
  }

  /// Метод для открытия файлового менеджера с сохраненным файлом
  Future<void> openFileManager(String filePath) async {
    try {
      // Попробуем открыть файл через системный файловый менеджер
      await Share.shareXFiles([XFile(filePath)]);
    } catch (e) {
      throw Exception('Не удалось открыть файловый менеджер: $e');
    }
  }

  /// Альтернативный метод экспорта через системный диалог выбора файла
  Future<void> exportWithSystemDialog(
    List<ThermalData> data,
    ExportFormat format,
  ) async {
    try {
      String content;
      String fileName;

      switch (format) {
        case ExportFormat.csv:
          content = await exportToCsv(data);
          fileName = 'povelika_points_${_getTimestamp()}.csv';
          break;
        case ExportFormat.json:
          content = await exportToJson(data);
          fileName = 'povelika_points_${_getTimestamp()}.json';
          break;
        case ExportFormat.kml:
          content = await exportToKml(data);
          fileName = 'povelika_points_${_getTimestamp()}.kml';
          break;
      }

      // Создаем файл во временной папке
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsString(content, encoding: utf8);

      print('Файл создан для альтернативного экспорта: ${file.path}');
      print('Размер файла: ${await file.length()} байт');

      // Пробуем несколько простых способов
      bool success = false;
      String lastError = '';

      // Способ 1: Простой Share с файлом
      try {
        print('Пробуем простой Share с файлом');
        await Share.shareXFiles([XFile(file.path)]);
        success = true;
        print('Простой Share успешен');
      } catch (e) {
        lastError = e.toString();
        print('Простой Share не сработал: $e');
      }

      // Способ 2: Share с текстом (для небольших данных)
      if (!success && content.length < 10000) {
        try {
          print('Пробуем Share с текстом');
          await Share.share(
            'Экспорт данных повилики\n\nФайл: $fileName\nТочек: ${data.length}\n\n$content',
            subject: 'Данные повилики - ${data.length} зон',
          );
          success = true;
          print('Share с текстом успешен');
        } catch (e) {
          lastError = e.toString();
          print('Share с текстом не сработал: $e');
        }
      }

      if (!success) {
        throw Exception('Не удалось поделиться файлом. Последняя ошибка: $lastError');
      }
    } catch (e) {
      throw Exception('Ошибка экспорта через системный диалог: $e');
    }
  }

  String _getTimestamp() {
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
  }
}

enum ExportFormat {
  csv('CSV', 'Таблица Excel/Google Sheets'),
  json('JSON', 'Структурированные данные'),
  kml('KML', 'Карта Google Earth');

  const ExportFormat(this.name, this.description);

  final String name;
  final String description;
}
