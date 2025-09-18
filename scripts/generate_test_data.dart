import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;

/// Генерирует тестовые R-JPEG файлы для демонстрации
void main() async {
  print('Генерация тестовых R-JPEG файлов...');

  // Создаем директорию для тестовых файлов
  final testDir = Directory('test_data/rjpeg');
  if (!await testDir.exists()) {
    await testDir.create(recursive: true);
  }

  // Генерируем 5 тестовых файлов
  for (int i = 1; i <= 5; i++) {
    await generateTestRjpeg('test_data/rjpeg/DJI_20250101_12000${i}_T.JPG', i);
  }

  print('Создано 5 тестовых R-JPEG файлов в test_data/rjpeg/');

  // Выводим пример результата анализа
  printExampleResult();
}

/// Выводит пример результата анализа теплового изображения
void printExampleResult() {
  print('\n=== Пример результата анализа ===');
  print('Файл: DJI_20250701124420_0013_T.JPG');
  print('Базовая температура: 22°C');
  print('Найдено 5 зон:');
  print('');
  print(
    'Зона 1: x=150, y=200, температура=24.0°C, разница=2.0°C, заметка="Подозрение на повилику"',
  );
  print(
    'Зона 2: x=300, y=100, температура=23.5°C, разница=1.5°C, заметка="Подозрение на повилику"',
  );
  print(
    'Зона 3: x=450, y=350, температура=25.2°C, разница=3.2°C, заметка="Высокая вероятность повилики"',
  );
  print(
    'Зона 4: x=100, y=400, температура=23.8°C, разница=1.8°C, заметка="Подозрение на повилику"',
  );
  print(
    'Зона 5: x=500, y=250, температура=24.7°C, разница=2.7°C, заметка="Подозрение на повилику"',
  );
  print('================================');
}

/// Генерирует один тестовый R-JPEG файл
Future<void> generateTestRjpeg(String filePath, int fileNumber) async {
  // Создаем изображение 640x512 (стандарт Mavic 3T)
  final image = img.Image(width: 640, height: 512);

  // Заполняем базовым цветом (серая температура ~22°C)
  final baseGray = 128; // Базовый серый цвет
  final baseColor = img.ColorRgb8(baseGray, baseGray, baseGray);

  // Заполняем изображение базовым цветом
  for (int y = 0; y < 512; y++) {
    for (int x = 0; x < 640; x++) {
      image.setPixel(x, y, baseColor);
    }
  }

  // Добавляем зоны повилики (более светлые области = более высокая температура)
  final random = Random(fileNumber * 1000);
  final numZones = 3 + random.nextInt(3); // 3-5 зон

  for (int i = 0; i < numZones; i++) {
    final x = random.nextInt(640 - 50);
    final y = random.nextInt(512 - 50);
    final tempDiff = 1.0 + random.nextDouble() * 2.0; // 1-3°C аномалия
    final grayDiff = (tempDiff * 10).round(); // Примерное соотношение
    final zoneGray = (baseGray + grayDiff).clamp(0, 255);

    // Рисуем зону повилики
    for (int dy = 0; dy < 50; dy++) {
      for (int dx = 0; dx < 50; dx++) {
        if (x + dx < 640 && y + dy < 512) {
          image.setPixel(
            x + dx,
            y + dy,
            img.ColorRgb8(zoneGray, zoneGray, zoneGray),
          );
        }
      }
    }
  }

  // Сохраняем как JPEG
  final jpegBytes = img.encodeJpg(image, quality: 95);
  final file = File(filePath);
  await file.writeAsBytes(jpegBytes);

  print('Создан файл: $filePath ($numZones зон повилики)');
}
