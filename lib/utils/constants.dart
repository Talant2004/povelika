class AppConstants {
  // Название приложения
  static const String appName = 'Povelika';
  static const String appVersion = '1.0.0';

  // База данных
  static const String databaseName = 'povelika.db';
  static const int databaseVersion = 1;

  // Тепловые данные
  static const double baseTemperature = 22.0; // Базовая температура в °C
  static const double temperatureThreshold = 1.0; // Порог аномалии в °C
  static const double criticalTemperatureThreshold =
      3.0; // Критический порог в °C

  // Точность GPS
  static const double defaultGpsAccuracy = 5.0; // метры
  static const double maxGpsAccuracy = 20.0; // метры

  // Размеры изображений
  static const int thermalImageWidth = 640;
  static const int thermalImageHeight = 512;
  static const int blockSize = 32; // Размер блока для анализа

  // Файлы
  static const List<String> supportedImageFormats = [
    'jpg',
    'jpeg',
    'png',
    'tiff',
    'tif',
  ];
  static const List<String> supportedThermalFormats = [
    'jpg', 'jpeg', // T-JPEG файлы
  ];

  // Директории
  static const String thermalDataDir = 'thermal_data';
  static const String verificationPhotosDir = 'verification_photos';
  static const String backupsDir = 'backups';
  static const String exportsDir = 'exports';

  // Цвета температурных зон (HEX)
  static const String normalZoneColor = '#4CAF50'; // Зеленый
  static const String lowAnomalyZoneColor = '#2196F3'; // Синий
  static const String highAnomalyZoneColor = '#FF9800'; // Оранжевый
  static const String criticalHighZoneColor = '#F44336'; // Красный
  static const String criticalLowZoneColor = '#9C27B0'; // Фиолетовый

  // Цвета приоритетов
  static const String lowPriorityColor = '#4CAF50'; // Зеленый
  static const String mediumPriorityColor = '#FF9800'; // Оранжевый
  static const String highPriorityColor = '#FF5722'; // Темно-оранжевый
  static const String criticalPriorityColor = '#F44336'; // Красный

  // Дозировки по умолчанию (мл/га)
  static const double defaultBiopreparationDosage = 200.0;
  static const double defaultPhytophageDosage = 500.0;
  static const double defaultFungicideDosage = 150.0;
  static const double defaultInsecticideDosage = 100.0;
  static const double defaultFertilizerDosage = 300.0;
  static const double defaultPreventiveDosage = 50.0;

  // Единицы измерения
  static const String dosageUnitMlPerHa = 'мл/га';
  static const String dosageUnitPcsPerHa = 'шт/га';
  static const String dosageUnitKgPerHa = 'кг/га';
  static const String dosageUnitLPerHa = 'л/га';

  // Временные ограничения
  static const int tempFileMaxAge = 7; // дней
  static const int backupRetentionDays = 30; // дней

  // Ограничения производительности
  static const int maxThermalDataPoints = 10000;
  static const int maxVerificationRecords = 5000;
  static const int maxTreatmentPlans = 100;
  static const int maxTreatmentZonesPerPlan = 50;

  // Настройки карты
  static const double defaultMapZoom = 16.0;
  static const double minMapZoom = 10.0;
  static const double maxMapZoom = 20.0;

  // Настройки экспорта
  static const String kmlNamespace = 'http://www.opengis.net/kml/2.2';
  static const String defaultCoordinateSystem = 'WGS84';

  // Сообщения об ошибках
  static const String errorFileNotFound = 'Файл не найден';
  static const String errorInvalidFormat = 'Неверный формат файла';
  static const String errorDatabaseOperation = 'Ошибка операции с базой данных';
  static const String errorNetworkConnection = 'Ошибка сетевого подключения';
  static const String errorGpsNotAvailable = 'GPS недоступен';
  static const String errorInsufficientStorage =
      'Недостаточно места на устройстве';

  // Сообщения об успехе
  static const String successDataImported = 'Данные успешно импортированы';
  static const String successDataExported = 'Данные успешно экспортированы';
  static const String successVerificationSaved = 'Верификация сохранена';
  static const String successPlanCreated = 'План создан';
  static const String successPlanUpdated = 'План обновлен';
  static const String successPlanDeleted = 'План удален';

  // Предупреждения
  static const String warningLowAccuracy = 'Низкая точность GPS';
  static const String warningOldData = 'Устаревшие данные';
  static const String warningIncompleteData = 'Неполные данные';
  static const String warningHighTemperature = 'Высокая температура обнаружена';
  static const String warningLowTemperature = 'Низкая температура обнаружена';

  // Информационные сообщения
  static const String infoNoData = 'Нет данных для отображения';
  static const String infoLoading = 'Загрузка...';
  static const String infoProcessing = 'Обработка...';
  static const String infoSaving = 'Сохранение...';
  static const String infoExporting = 'Экспорт...';

  // Настройки UI
  static const double defaultPadding = 16.0;
  static const double defaultMargin = 8.0;
  static const double defaultBorderRadius = 8.0;
  static const double defaultElevation = 2.0;

  // Анимации
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Размеры иконок
  static const double smallIconSize = 16.0;
  static const double mediumIconSize = 24.0;
  static const double largeIconSize = 32.0;
  static const double extraLargeIconSize = 48.0;

  // Размеры шрифтов
  static const double smallFontSize = 12.0;
  static const double mediumFontSize = 14.0;
  static const double largeFontSize = 16.0;
  static const double extraLargeFontSize = 18.0;
  static const double titleFontSize = 20.0;
  static const double headlineFontSize = 24.0;

  // Настройки отладки
  static const bool enableDebugLogs = true;
  static const bool enablePerformanceLogs = false;
  static const bool enableNetworkLogs = false;

  // Версии API
  static const String djiSdkVersion = '4.16.0';
  static const String flutterMapVersion = '6.1.0';
  static const String sqfliteVersion = '2.3.0';

  // Регулятивные требования
  static const String regulatoryAuthority = 'Росавиация';
  static const String requiredRemoteId = 'Remote ID через MaVLink';
  static const String dataRetentionPeriod = '3 года';

  // Поддерживаемые языки
  static const List<String> supportedLanguages = ['ru', 'en'];
  static const String defaultLanguage = 'ru';

  // Поддерживаемые регионы
  static const List<String> supportedRegions = ['RU', 'EU', 'US'];
  static const String defaultRegion = 'RU';
}
