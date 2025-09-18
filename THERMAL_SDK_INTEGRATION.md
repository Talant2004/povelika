# Интеграция DJI Thermal SDK v1.7

## Текущее состояние
Приложение готово для интеграции DJI Thermal SDK v1.7. Все необходимые изменения в коде уже внесены.

## Шаги для получения и интеграции Thermal SDK

### 1. Скачивание Android-версии Thermal SDK v1.7

1. Перейдите на [developer.dji.com/downloads/thermal-sdk/](https://developer.dji.com/downloads/thermal-sdk/)
2. Зарегистрируйтесь (бесплатно)
3. Скачайте Android-версию Thermal SDK v1.7

**Ожидаемые файлы:**
- `dji-thermal-sdk.jar` (Java API)
- `.so` файлы для ARM64-v8a (например, `libdirp.so`)

### 2. Размещение файлов SDK

#### JAR файл:
```bash
# Поместите dji-thermal-sdk.jar в:
android/app/libs/dji-thermal-sdk.jar
```

#### Native библиотеки (.so):
```bash
# Поместите .so файлы в:
android/app/src/main/jniLibs/arm64-v8a/
```

### 3. Активация Thermal SDK в коде

#### В `android/app/build.gradle.kts`:
Раскомментируйте строку:
```kotlin
dependencies {
    implementation(files("libs/dji-thermal-sdk.jar")) // Раскомментируйте эту строку
}
```

#### В `MainActivity.kt`:
1. Раскомментируйте импорт:
```kotlin
import dji.thermal.ThermalImage
```

2. Раскомментируйте методы `analyzeRjpegForCuscuta` и `calculateBlockAverage`

3. Закомментируйте заглушку `analyzeRjpegForCuscutaStub`

### 4. Тестирование

#### Сборка приложения:
```bash
flutter clean
flutter pub get
flutter build apk --release
```

#### Установка на DJI RC Pro:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

#### Проверка логов:
```bash
adb logcat | grep povelika
```

**Ожидаемый результат:**
```
I/povelika: Найдено X зон с подозрением на повилику в /path/to/file.JPG
```

## Функциональность после интеграции

### Анализ R-JPEG:
- ✅ Извлечение температуры каждого пикселя (640x512) с точностью ~0.1°C
- ✅ Разделение на блоки 20x20 (оптимизация для 4 ГБ RAM)
- ✅ Вычисление средней температуры блока
- ✅ Сравнение с базовой температурой (центр или EXIF ThermalRefTemp)
- ✅ Помечание зон с аномалиями 1–3°C как `highAnomaly`

### Сохранение данных:
- ✅ Создание `ThermalData` для каждой зоны
- ✅ ID: `{имя_файла}_{x}_{y}` (например, `DJI_20250701124420_0013_T_150_200`)
- ✅ Сохранение в SQLite с температурой, разницей, заметкой

### Отображение:
- ✅ `ThermalMapScreen`: Маркеры зон с цветом по `TemperatureZone.highAnomaly`
- ✅ `VerificationScreen`: Детали зон для проверки агрономом
- ✅ Логи показывают количество найденных зон

## Пример результата

**Файл:** `DJI_20250701124420_0013_T.JPG`
**Базовая температура:** 22°C
**Найдено зон:**

1. **Зона 1:** x=150, y=200, температура=24.0°C, разница=2.0°C
2. **Зона 2:** x=300, y=100, температура=23.5°C, разница=1.5°C
3. **Зона 3:** x=450, y=350, температура=24.8°C, разница=2.8°C

## Оптимизация для DJI RC Pro

- **Блок 20x20 пикселей** - снижает нагрузку на память
- **Асинхронная обработка** - через `Isolate.spawn` в Dart
- **Кэширование данных** - в SQLite для оффлайн работы
- **Лимит файлов** - до 50 файлов за раз

## Устранение неполадок

### Ошибка сборки:
```bash
flutter build apk --verbose > build.log
```

### Проверка JAR файла:
```bash
# Убедитесь, что файл существует:
ls -la android/app/libs/dji-thermal-sdk.jar
```

### Проверка .so файлов:
```bash
# Убедитесь, что файлы существуют:
ls -la android/app/src/main/jniLibs/arm64-v8a/
```

## Альтернатива: Тестирование на ПК

Если Android-версия недоступна, протестируйте текущий архив на ПК:

```bash
# Windows:
.\dji_irp.exe -s <R-JPEG> -a measure -o temps.raw

# Проверьте temps.raw (FLOAT32) на аномалии 1–3°C
```

## Итог

**Сейчас:** Приложение симулирует зоны повилики (ненастоящие)
**После Thermal SDK:** Реальный анализ температур (1–3°C), точное определение зон повилики
