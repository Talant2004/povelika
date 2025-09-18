# Настройка DJI Thermal SDK для Povelika

## Обзор

Приложение Povelika теперь поддерживает анализ тепловых изображений DJI Mavic 3T с помощью DJI Thermal SDK. Это позволяет:

- Читать R-JPEG файлы с SD-карты дрона
- Извлекать реальные температуры пикселей с точностью ~0.1°C
- Анализировать изображения блоками 20x20 пикселей для оптимизации
- Находить зоны с аномалиями 1-3°C (подозрение на повилику)
- Сохранять результаты в SQLite базу данных

## Установка DJI Thermal SDK

### 1. Скачивание SDK

1. Перейдите на [DJI Developer Portal](https://developer.dji.com/)
2. Зарегистрируйтесь или войдите в аккаунт
3. Скачайте DJI Thermal SDK для Android
4. Извлеките архив

### 2. Добавление файлов в проект

#### JAR файл
```bash
# Скопируйте dji-thermal-sdk.jar в:
android/app/libs/dji-thermal-sdk.jar
```

#### Native библиотеки
```bash
# Скопируйте .so файлы в соответствующие директории:
android/app/src/main/jniLibs/arm64-v8a/libdji_thermal_sdk.so
android/app/src/main/jniLibs/armeabi-v7a/libdji_thermal_sdk.so
```

### 3. Обновление build.gradle

Файл `android/app/build.gradle.kts` уже настроен:

```kotlin
dependencies {
    // DJI Thermal SDK
    implementation(files("libs/dji-thermal-sdk.jar"))
    
    // Дополнительные зависимости
    implementation("androidx.exifinterface:exifinterface:1.3.6")
    implementation("com.github.bumptech.glide:glide:4.16.0")
}
```

## Использование

### 1. Импорт R-JPEG файлов

1. Запустите приложение Povelika
2. Нажмите кнопку "+" (FloatingActionButton)
3. Выберите "R-JPEG файлы"
4. Выберите тепловизионные файлы с SD-карты (файлы с "_T.JPG")

### 2. Анализ изображений

Приложение автоматически:
- Читает EXIF данные (ThermalRefTemp, ThermalGain, ThermalOffset)
- Извлекает реальные температуры через DJI Thermal SDK
- Анализирует изображение блоками 20x20 пикселей
- Находит зоны с аномалиями 1-3°C
- Помечает их как "Подозрение на повилику (кускуту)"

### 3. Просмотр результатов

- **Тепловая карта**: Визуализация зон на карте
- **Верификация**: Список найденных зон с детальной информацией
- **Статистика**: Количество зон по типам

## Структура данных

### ThermalData модель

```dart
class ThermalData {
  final String id;                    // Уникальный ID зоны
  final double latitude;              // GPS широта
  final double longitude;             // GPS долгота
  final double temperature;           // Температура зоны
  final double? temperatureDifference; // Разница с базовой температурой
  final int? x;                       // X координата на изображении
  final int? y;                       // Y координата на изображении
  final int? width;                   // Ширина зоны
  final int? height;                  // Высота зоны
  final String? notes;                // Заметки (например, "Подозрение на повилику")
  final TemperatureZone zone;         // Тип температурной зоны
  final String? rjpegPath;            // Путь к R-JPEG файлу
  // ... другие поля
}
```

### Пример результата

```
Файл: DJI_20250701124420_0013_T.JPG
Базовая температура: 22°C
Найдено 5 зон:

Зона 1: x=150, y=200, температура=24.0°C, разница=2.0°C, заметка="Подозрение на повилику"
Зона 2: x=300, y=100, температура=23.5°C, разница=1.5°C, заметка="Подозрение на повилику"
Зона 3: x=450, y=350, температура=25.2°C, разница=3.2°C, заметка="Высокая вероятность повилики"
Зона 4: x=100, y=400, температура=23.8°C, разница=1.8°C, заметка="Подозрение на повилику"
Зона 5: x=500, y=250, температура=24.7°C, разница=2.7°C, заметка="Подозрение на повилику"
```

## Технические детали

### Android интеграция

- **MainActivity.kt**: Обработка вызовов от Flutter через MethodChannel
- **ThermalAnalysisService**: Анализ R-JPEG файлов с помощью DJI SDK
- **FileService**: Управление файлами и импорт данных

### Алгоритм анализа

1. **Чтение R-JPEG**: Загрузка файла и извлечение EXIF данных
2. **Инициализация Thermal SDK**: Создание ThermalImage объекта
3. **Блочный анализ**: Разделение изображения на блоки 20x20 пикселей
4. **Расчет температур**: Использование `thermalImage.getTemperatureAt(x, y)`
5. **Поиск аномалий**: Сравнение с базовой температурой (1-3°C разница)
6. **Сохранение результатов**: Создание ThermalData записей

### Оптимизация производительности

- **Блочный анализ**: Снижает нагрузку на память (4 ГБ RAM)
- **Асинхронность**: Использование Isolate.spawn в Dart
- **Шаг 20 пикселей**: Оптимизация для DJI RC Pro
- **Время анализа**: ~10-20 секунд на изображение 640x512

## Отладка

### Логи

```bash
# Просмотр логов приложения
adb logcat | grep povelika

# Просмотр ошибок теплового анализа
adb logcat | grep THERMAL_ERROR
```

### Возможные проблемы

1. **UnsatisfiedLinkError**: DJI Thermal SDK .so файлы не найдены
2. **ClassNotFoundException**: dji-thermal-sdk.jar не добавлен
3. **Нет зон найдено**: Проверьте формат R-JPEG файлов
4. **Ошибки анализа**: Проверьте логи и валидность файлов

### Тестирование

1. Используйте тестовые R-JPEG файлы из `test_data/rjpeg/`
2. Проверьте импорт через "Тестовые данные" в приложении
3. Убедитесь, что зоны отображаются в верификации

## Лицензирование

DJI Thermal SDK требует лицензирования от DJI. Убедитесь, что у вас есть:
- Активная лицензия DJI Developer
- Разрешение на использование Thermal SDK
- Соответствие условиям использования DJI

## Поддержка

- [DJI Developer Documentation](https://developer.dji.com/)
- [DJI Thermal SDK Guide](https://developer.dji.com/thermal-sdk/)
- [Povelika GitHub Issues](https://github.com/your-repo/povelika/issues)

