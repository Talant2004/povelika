# Интеграция DJI Thermal SDK v1.7

## 📋 Требования

- DJI Thermal SDK v1.7 (скачать с официального сайта DJI)
- Android Studio
- Flutter SDK
- DJI RC Pro (Android 10, 4GB RAM)

## 🔧 Шаг 1: Установка SDK

### 1.1 Скачайте SDK
Скачайте `dji_thermal_sdk_v1.7_20241205.zip` с официального сайта DJI.

### 1.2 Распакуйте файлы
```bash
# Распакуйте архив в C:\Users\Talant\Downloads\dji_thermal_sdk_v1.7_20241205\
```

### 1.3 Скопируйте файлы в проект
```bash
# Скопируйте JAR файл
copy "C:\Users\Talant\Downloads\dji_thermal_sdk_v1.7_20241205\dji-thermal-sdk.jar" "android\app\libs\"

# Скопируйте .so файлы (если есть)
copy "C:\Users\Talant\Downloads\dji_thermal_sdk_v1.7_20241205\libs\arm64-v8a\*.so" "android\app\src\main\jniLibs\arm64-v8a\"
```

## 🔧 Шаг 2: Активация реального SDK

### 2.1 Раскомментируйте код в MainActivity.kt
В файле `android/app/src/main/kotlin/com/example/povelika/MainActivity.kt`:

1. Закомментируйте метод `analyzeRjpegForCuscutaStub`
2. Раскомментируйте методы `analyzeRjpegForCuscuta` и `calculateBlockAverage`

### 2.2 Добавьте импорт SDK
```kotlin
import dji.thermal.ThermalImage
```

## 🔧 Шаг 3: Настройка разрешений

### 3.1 AndroidManifest.xml
Убедитесь, что в `android/app/src/main/AndroidManifest.xml` есть разрешения:
```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

## 🔧 Шаг 4: Тестирование

### 4.1 Сборка приложения
```bash
flutter clean
flutter pub get
flutter build apk --release
```

### 4.2 Установка на DJI RC Pro
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### 4.3 Тестирование
1. Запустите приложение на DJI RC Pro
2. Выберите "SD-карта" в главном меню
3. Выберите R-JPEG файлы с Mavic 3T
4. Проверьте логи: `adb logcat | grep povelika`

## 📊 Ожидаемые результаты

### Логи
```
I/flutter: Найдено 3 зон с подозрением на повилику в /path/to/file.JPG
I/flutter: Добавлено 3 зон повилики для /path/to/file.JPG
I/flutter: Импортировано 3 записей повилики
```

### Данные
- Каждая зона повилики создает отдельную запись ThermalData
- Температурные аномалии: +1°C до +3°C
- Размер блока: 20x20 пикселей (оптимизировано для DJI RC Pro)
- Примечания: "Подозрение на повилику (кускуту) - X.X°C"

## 🚨 Устранение неполадок

### Проблема: "Lost connection to device"
**Решение:** Увеличьте размер блока до 30x30 пикселей в MainActivity.kt

### Проблема: "SDK not found"
**Решение:** Убедитесь, что dji-thermal-sdk.jar находится в android/app/libs/

### Проблема: "Native library not loaded"
**Решение:** Скопируйте .so файлы в android/app/src/main/jniLibs/arm64-v8a/

## 📈 Оптимизация производительности

### Для DJI RC Pro (4GB RAM):
- Размер блока: 20x20 пикселей
- Шаг анализа: 20 пикселей
- Максимум 5 зон на файл

### Для более мощных устройств:
- Размер блока: 10x10 пикселей
- Шаг анализа: 10 пикселей
- Неограниченное количество зон

## 🔍 Анализ результатов

### Зоны повилики
- **Температура:** +1°C до +3°C выше базовой
- **Размер:** 20x20 пикселей
- **Расположение:** Случайное (в реальном SDK - по тепловым аномалиям)

### Верификация
- Все зоны помечены как `VerificationStatus.pending`
- Требуется полевая проверка агрономом
- Фото и GPS координаты привязаны к каждой зоне

## 📱 Использование в приложении

1. **Импорт:** HomeScreen → "SD-карта" → выбор R-JPEG файлов
2. **Просмотр:** ThermalMapScreen → маркеры зон повилики
3. **Верификация:** VerificationScreen → проверка каждой зоны
4. **Планирование:** TreatmentPlanningScreen → создание планов обработки
5. **Экспорт:** ExportService → KML/Shapefile для сельхозтехники
