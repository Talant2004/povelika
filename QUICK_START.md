# Povelika - Быстрый старт

## 🚀 Запуск за 5 минут

### 1. Установка зависимостей

```bash
# Установите Flutter SDK 3.8.1+
# Скачайте с https://flutter.dev/docs/get-started/install

# Проверьте установку
flutter doctor
```

### 2. Клонирование проекта

```bash
git clone <repository-url>
cd povelika
```

### 3. Установка пакетов

```bash
flutter pub get
```

### 4. Генерация кода

```bash
flutter packages pub run build_runner build
```

### 5. Запуск приложения

```bash
# Debug режим
flutter run

# Release режим
flutter run --release
```

## 📱 Установка на DJI RC Pro

### 1. Подготовка устройства

1. Включите режим разработчика
2. Включите отладку по USB
3. Разрешите установку из неизвестных источников

### 2. Сборка APK

```bash
flutter build apk --release
```

### 3. Установка

```bash
# Через ADB
adb install build/app/outputs/flutter-apk/app-release.apk

# Или через SD-карту
# Скопируйте APK на SD-карту и установите на устройстве
```

## 🔥 Первое использование

### 1. Запуск приложения

1. Откройте Povelika на DJI RC Pro
2. Примите условия использования
3. Настройте базовые параметры

### 2. Импорт тестовых данных

```dart
// В коде приложения
final sampleData = SampleData.getSampleThermalData();
for (final data in sampleData) {
  await databaseService.insertThermalData(data);
}
```

### 3. Просмотр данных

1. Откройте раздел "Тепловая карта"
2. Изучите тестовые данные
3. Попробуйте фильтры и настройки

## 🛠️ Разработка

### 1. Структура проекта

```
lib/
├── models/          # Модели данных
├── services/        # Бизнес-логика
├── screens/         # Экраны UI
├── widgets/         # Переиспользуемые виджеты
├── utils/           # Утилиты
└── main.dart        # Точка входа
```

### 2. Основные компоненты

- **ThermalData**: Тепловые данные
- **VerificationRecord**: Верификация
- **TreatmentPlan**: Планы обработок
- **DatabaseService**: Работа с БД
- **ThermalAnalysisService**: Анализ данных

### 3. Добавление новой функции

1. Создайте модель в `models/`
2. Добавьте сервис в `services/`
3. Создайте экран в `screens/`
4. Добавьте тесты в `test/`

## 📊 Примеры использования

### Импорт данных

```dart
final fileService = FileService();
final thermalData = await fileService.importRjpegFiles(filePaths);
```

### Анализ данных

```dart
final analysisService = ThermalAnalysisService();
final result = await analysisService.analyzeRjpegFile(filePath);
```

### Создание плана

```dart
final plan = TreatmentPlan(
  name: 'Мой план',
  zones: zones,
  status: TreatmentStatus.scheduled,
);
await databaseService.insertTreatmentPlan(plan);
```

### Экспорт данных

```dart
final exportService = ExportService();
final kmlPath = await exportService.exportThermalDataToKml(thermalData);
```

## 🧪 Тестирование

### Запуск тестов

```bash
# Все тесты
flutter test

# Конкретный тест
flutter test test/widget_test.dart

# С покрытием
flutter test --coverage
```

### Тестирование на устройстве

```bash
# Debug режим
flutter run --debug

# Profile режим
flutter run --profile
```

## 📚 Документация

### Основная документация

- **README.md**: Обзор проекта
- **USAGE_GUIDE.md**: Руководство пользователя
- **API_DOCUMENTATION.md**: Техническая документация
- **BUILD_INSTRUCTIONS.md**: Инструкции по сборке

### Дополнительная документация

- **CHANGELOG.md**: История изменений
- **PROJECT_SUMMARY.md**: Сводка проекта
- **QUICK_START.md**: Быстрый старт (этот файл)

## 🐛 Устранение неполадок

### Частые проблемы

1. **Ошибки сборки**
   ```bash
   flutter clean
   flutter pub get
   flutter packages pub run build_runner build
   ```

2. **Ошибки зависимостей**
   ```bash
   flutter pub upgrade
   flutter pub deps
   ```

3. **Ошибки Android**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   flutter clean
   flutter pub get
   ```

### Получение помощи

1. Проверьте документацию
2. Поищите в GitHub Issues
3. Создайте новый issue
4. Опишите проблему подробно

## 🚀 Следующие шаги

### Для пользователей

1. Изучите руководство пользователя
2. Попробуйте все функции
3. Создайте свой первый план обработки
4. Экспортируйте данные

### Для разработчиков

1. Изучите API документацию
2. Посмотрите примеры использования
3. Добавьте новую функцию
4. Создайте pull request

### Для исследователей

1. Изучите алгоритмы анализа
2. Добавьте новые типы обработок
3. Улучшите точность анализа
4. Поделитесь результатами

## 📞 Поддержка

### Каналы поддержки

- **GitHub**: [Issues](https://github.com/your-repo/issues)
- **Email**: support@povelika.com
- **Документация**: [docs/](docs/)

### Процесс поддержки

1. Проверьте документацию
2. Поищите в FAQ
3. Создайте issue
4. Опишите проблему
5. Приложите логи

## 🎯 Цели проекта

### Краткосрочные (1-3 месяца)

- Стабильная работа на DJI RC Pro
- Полная функциональность импорта/экспорта
- Улучшенная документация
- Пользовательские тесты

### Среднесрочные (3-6 месяцев)

- Интеграция с DJI Mobile SDK
- Реальное время обработки
- Улучшенная аналитика
- Синхронизация с облаком

### Долгосрочные (6+ месяцев)

- Машинное обучение
- Веб-интерфейс
- API для внешних систем
- Поддержка других дронов

## 🏆 Достижения

### Что уже сделано

✅ Полная архитектура приложения  
✅ Модели данных и сервисы  
✅ UI для всех основных функций  
✅ База данных SQLite  
✅ Экспорт в KML и PDF  
✅ Документация и примеры  
✅ Тесты и CI/CD  
✅ Оптимизация для мобильных устройств  

### Что в планах

🔄 Интеграция с DJI Mobile SDK  
🔄 Машинное обучение  
🔄 Веб-интерфейс  
🔄 API для внешних систем  

## 🎉 Заключение

Povelika готов к использованию! Следуйте инструкциям выше, чтобы быстро начать работу с приложением.

Для получения дополнительной информации обратитесь к полной документации проекта.

---

**Povelika** - Точное земледелие с тепловизионным анализом 🚁🌱

*Версия: 1.0.0*  
*Дата: 17 сентября 2024*
