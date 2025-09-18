import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class AppSettings {
  static final AppSettings _instance = AppSettings._internal();
  factory AppSettings() => _instance;
  AppSettings._internal();

  SharedPreferences? _prefs;

  /// Инициализирует настройки
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Получает значение настройки
  T? getSetting<T>(String key, T? defaultValue) {
    if (_prefs == null) return defaultValue;

    if (T == String) {
      return _prefs!.getString(key) as T? ?? defaultValue;
    } else if (T == int) {
      return _prefs!.getInt(key) as T? ?? defaultValue;
    } else if (T == double) {
      return _prefs!.getDouble(key) as T? ?? defaultValue;
    } else if (T == bool) {
      return _prefs!.getBool(key) as T? ?? defaultValue;
    } else if (T == List<String>) {
      return _prefs!.getStringList(key) as T? ?? defaultValue;
    } else {
      return defaultValue;
    }
  }

  /// Устанавливает значение настройки
  Future<bool> setSetting<T>(String key, T value) async {
    if (_prefs == null) return false;

    if (T == String) {
      return await _prefs!.setString(key, value as String);
    } else if (T == int) {
      return await _prefs!.setInt(key, value as int);
    } else if (T == double) {
      return await _prefs!.setDouble(key, value as double);
    } else if (T == bool) {
      return await _prefs!.setBool(key, value as bool);
    } else if (T == List<String>) {
      return await _prefs!.setStringList(key, value as List<String>);
    } else {
      return false;
    }
  }

  /// Удаляет настройку
  Future<bool> removeSetting(String key) async {
    if (_prefs == null) return false;
    return await _prefs!.remove(key);
  }

  /// Очищает все настройки
  Future<bool> clearSettings() async {
    if (_prefs == null) return false;
    return await _prefs!.clear();
  }

  // Настройки пользователя
  String get userName => getSetting<String>('user_name', '') ?? '';
  set userName(String value) => setSetting('user_name', value);

  String get userEmail => getSetting<String>('user_email', '') ?? '';
  set userEmail(String value) => setSetting('user_email', value);

  String get userPhone => getSetting<String>('user_phone', '') ?? '';
  set userPhone(String value) => setSetting('user_phone', value);

  String get organization => getSetting<String>('organization', '') ?? '';
  set organization(String value) => setSetting('organization', value);

  // Настройки приложения
  String get language =>
      getSetting<String>('language', AppConstants.defaultLanguage) ??
      AppConstants.defaultLanguage;
  set language(String value) => setSetting('language', value);

  String get region =>
      getSetting<String>('region', AppConstants.defaultRegion) ??
      AppConstants.defaultRegion;
  set region(String value) => setSetting('region', value);

  bool get isFirstLaunch => getSetting<bool>('is_first_launch', true) ?? true;
  set isFirstLaunch(bool value) => setSetting('is_first_launch', value);

  bool get enableNotifications =>
      getSetting<bool>('enable_notifications', true) ?? true;
  set enableNotifications(bool value) =>
      setSetting('enable_notifications', value);

  bool get enableLocationServices =>
      getSetting<bool>('enable_location_services', true) ?? true;
  set enableLocationServices(bool value) =>
      setSetting('enable_location_services', value);

  bool get enableAutoSync =>
      getSetting<bool>('enable_auto_sync', false) ?? false;
  set enableAutoSync(bool value) => setSetting('enable_auto_sync', value);

  // Настройки теплового анализа
  double get baseTemperature =>
      getSetting<double>('base_temperature', AppConstants.baseTemperature) ??
      AppConstants.baseTemperature;
  set baseTemperature(double value) => setSetting('base_temperature', value);

  double get temperatureThreshold =>
      getSetting<double>(
        'temperature_threshold',
        AppConstants.temperatureThreshold,
      ) ??
      AppConstants.temperatureThreshold;
  set temperatureThreshold(double value) =>
      setSetting('temperature_threshold', value);

  double get criticalTemperatureThreshold =>
      getSetting<double>(
        'critical_temperature_threshold',
        AppConstants.criticalTemperatureThreshold,
      ) ??
      AppConstants.criticalTemperatureThreshold;
  set criticalTemperatureThreshold(double value) =>
      setSetting('critical_temperature_threshold', value);

  bool get enableAutoAnalysis =>
      getSetting<bool>('enable_auto_analysis', true) ?? true;
  set enableAutoAnalysis(bool value) =>
      setSetting('enable_auto_analysis', value);

  bool get enableSoundAlerts =>
      getSetting<bool>('enable_sound_alerts', true) ?? true;
  set enableSoundAlerts(bool value) => setSetting('enable_sound_alerts', value);

  bool get enableVibrationAlerts =>
      getSetting<bool>('enable_vibration_alerts', true) ?? true;
  set enableVibrationAlerts(bool value) =>
      setSetting('enable_vibration_alerts', value);

  // Настройки GPS
  double get defaultGpsAccuracy =>
      getSetting<double>(
        'default_gps_accuracy',
        AppConstants.defaultGpsAccuracy,
      ) ??
      AppConstants.defaultGpsAccuracy;
  set defaultGpsAccuracy(double value) =>
      setSetting('default_gps_accuracy', value);

  double get maxGpsAccuracy =>
      getSetting<double>('max_gps_accuracy', AppConstants.maxGpsAccuracy) ??
      AppConstants.maxGpsAccuracy;
  set maxGpsAccuracy(double value) => setSetting('max_gps_accuracy', value);

  bool get enableGpsLogging =>
      getSetting<bool>('enable_gps_logging', true) ?? true;
  set enableGpsLogging(bool value) => setSetting('enable_gps_logging', value);

  // Настройки карты
  double get defaultMapZoom =>
      getSetting<double>('default_map_zoom', AppConstants.defaultMapZoom) ??
      AppConstants.defaultMapZoom;
  set defaultMapZoom(double value) => setSetting('default_map_zoom', value);

  String get mapProvider =>
      getSetting<String>('map_provider', 'openstreetmap') ?? 'openstreetmap';
  set mapProvider(String value) => setSetting('map_provider', value);

  bool get showThermalOverlay =>
      getSetting<bool>('show_thermal_overlay', true) ?? true;
  set showThermalOverlay(bool value) =>
      setSetting('show_thermal_overlay', value);

  bool get showGpsTrack => getSetting<bool>('show_gps_track', true) ?? true;
  set showGpsTrack(bool value) => setSetting('show_gps_track', value);

  // Настройки экспорта
  String get defaultExportFormat =>
      getSetting<String>('default_export_format', 'kml') ?? 'kml';
  set defaultExportFormat(String value) =>
      setSetting('default_export_format', value);

  bool get includeMetadata =>
      getSetting<bool>('include_metadata', true) ?? true;
  set includeMetadata(bool value) => setSetting('include_metadata', value);

  bool get includePhotos => getSetting<bool>('include_photos', true) ?? true;
  set includePhotos(bool value) => setSetting('include_photos', value);

  String get exportDirectory =>
      getSetting<String>('export_directory', '') ?? '';
  set exportDirectory(String value) => setSetting('export_directory', value);

  // Настройки базы данных
  int get databaseVersion =>
      getSetting<int>('database_version', AppConstants.databaseVersion) ??
      AppConstants.databaseVersion;
  set databaseVersion(int value) => setSetting('database_version', value);

  bool get enableDataCompression =>
      getSetting<bool>('enable_data_compression', true) ?? true;
  set enableDataCompression(bool value) =>
      setSetting('enable_data_compression', value);

  int get maxDataRetentionDays =>
      getSetting<int>('max_data_retention_days', 365) ?? 365;
  set maxDataRetentionDays(int value) =>
      setSetting('max_data_retention_days', value);

  bool get enableAutoBackup =>
      getSetting<bool>('enable_auto_backup', true) ?? true;
  set enableAutoBackup(bool value) => setSetting('enable_auto_backup', value);

  int get backupIntervalHours =>
      getSetting<int>('backup_interval_hours', 24) ?? 24;
  set backupIntervalHours(int value) =>
      setSetting('backup_interval_hours', value);

  // Настройки производительности
  int get maxThermalDataPoints =>
      getSetting<int>(
        'max_thermal_data_points',
        AppConstants.maxThermalDataPoints,
      ) ??
      AppConstants.maxThermalDataPoints;
  set maxThermalDataPoints(int value) =>
      setSetting('max_thermal_data_points', value);

  bool get enableCaching => getSetting<bool>('enable_caching', true) ?? true;
  set enableCaching(bool value) => setSetting('enable_caching', value);

  int get cacheSizeMB => getSetting<int>('cache_size_mb', 100) ?? 100;
  set cacheSizeMB(int value) => setSetting('cache_size_mb', value);

  bool get enableImageCompression =>
      getSetting<bool>('enable_image_compression', true) ?? true;
  set enableImageCompression(bool value) =>
      setSetting('enable_image_compression', value);

  int get imageQuality => getSetting<int>('image_quality', 85) ?? 85;
  set imageQuality(int value) => setSetting('image_quality', value);

  // Настройки отладки
  bool get enableDebugLogs =>
      getSetting<bool>('enable_debug_logs', AppConstants.enableDebugLogs) ??
      AppConstants.enableDebugLogs;
  set enableDebugLogs(bool value) => setSetting('enable_debug_logs', value);

  bool get enablePerformanceLogs =>
      getSetting<bool>(
        'enable_performance_logs',
        AppConstants.enablePerformanceLogs,
      ) ??
      AppConstants.enablePerformanceLogs;
  set enablePerformanceLogs(bool value) =>
      setSetting('enable_performance_logs', value);

  bool get enableNetworkLogs =>
      getSetting<bool>('enable_network_logs', AppConstants.enableNetworkLogs) ??
      AppConstants.enableNetworkLogs;
  set enableNetworkLogs(bool value) => setSetting('enable_network_logs', value);

  // Настройки безопасности
  bool get enableDataEncryption =>
      getSetting<bool>('enable_data_encryption', true) ?? true;
  set enableDataEncryption(bool value) =>
      setSetting('enable_data_encryption', value);

  bool get requireAuthentication =>
      getSetting<bool>('require_authentication', false) ?? false;
  set requireAuthentication(bool value) =>
      setSetting('require_authentication', value);

  int get sessionTimeoutMinutes =>
      getSetting<int>('session_timeout_minutes', 30) ?? 30;
  set sessionTimeoutMinutes(int value) =>
      setSetting('session_timeout_minutes', value);

  // Настройки уведомлений
  bool get enableTemperatureAlerts =>
      getSetting<bool>('enable_temperature_alerts', true) ?? true;
  set enableTemperatureAlerts(bool value) =>
      setSetting('enable_temperature_alerts', value);

  bool get enableVerificationReminders =>
      getSetting<bool>('enable_verification_reminders', true) ?? true;
  set enableVerificationReminders(bool value) =>
      setSetting('enable_verification_reminders', value);

  bool get enableTreatmentReminders =>
      getSetting<bool>('enable_treatment_reminders', true) ?? true;
  set enableTreatmentReminders(bool value) =>
      setSetting('enable_treatment_reminders', value);

  int get reminderIntervalHours =>
      getSetting<int>('reminder_interval_hours', 6) ?? 6;
  set reminderIntervalHours(int value) =>
      setSetting('reminder_interval_hours', value);

  // Настройки темы
  String get themeMode =>
      getSetting<String>('theme_mode', 'system') ?? 'system';
  set themeMode(String value) => setSetting('theme_mode', value);

  String get primaryColor =>
      getSetting<String>('primary_color', AppConstants.normalZoneColor) ??
      AppConstants.normalZoneColor;
  set primaryColor(String value) => setSetting('primary_color', value);

  double get fontSize =>
      getSetting<double>('font_size', AppConstants.mediumFontSize) ??
      AppConstants.mediumFontSize;
  set fontSize(double value) => setSetting('font_size', value);

  // Настройки DJI
  String get djiSdkVersion =>
      getSetting<String>('dji_sdk_version', AppConstants.djiSdkVersion) ??
      AppConstants.djiSdkVersion;
  set djiSdkVersion(String value) => setSetting('dji_sdk_version', value);

  bool get enableDjiLogging =>
      getSetting<bool>('enable_dji_logging', false) ?? false;
  set enableDjiLogging(bool value) => setSetting('enable_dji_logging', value);

  String get djiAppKey => getSetting<String>('dji_app_key', '') ?? '';
  set djiAppKey(String value) => setSetting('dji_app_key', value);

  // Настройки регулятивных требований
  String get regulatoryAuthority =>
      getSetting<String>(
        'regulatory_authority',
        AppConstants.regulatoryAuthority,
      ) ??
      AppConstants.regulatoryAuthority;
  set regulatoryAuthority(String value) =>
      setSetting('regulatory_authority', value);

  String get requiredRemoteId =>
      getSetting<String>('required_remote_id', AppConstants.requiredRemoteId) ??
      AppConstants.requiredRemoteId;
  set requiredRemoteId(String value) => setSetting('required_remote_id', value);

  String get dataRetentionPeriod =>
      getSetting<String>(
        'data_retention_period',
        AppConstants.dataRetentionPeriod,
      ) ??
      AppConstants.dataRetentionPeriod;
  set dataRetentionPeriod(String value) =>
      setSetting('data_retention_period', value);

  // Методы для работы с настройками
  Future<Map<String, dynamic>> exportSettings() async {
    if (_prefs == null) return {};

    final settings = <String, dynamic>{};
    final keys = _prefs!.getKeys();

    for (final key in keys) {
      final value = _prefs!.get(key);
      if (value != null) {
        settings[key] = value;
      }
    }

    return settings;
  }

  Future<bool> importSettings(Map<String, dynamic> settings) async {
    if (_prefs == null) return false;

    try {
      for (final entry in settings.entries) {
        final key = entry.key;
        final value = entry.value;

        if (value is String) {
          await _prefs!.setString(key, value);
        } else if (value is int) {
          await _prefs!.setInt(key, value);
        } else if (value is double) {
          await _prefs!.setDouble(key, value);
        } else if (value is bool) {
          await _prefs!.setBool(key, value);
        } else if (value is List) {
          await _prefs!.setStringList(key, value.cast<String>());
        }
      }
      return true;
    } catch (e) {
      print('Ошибка импорта настроек: $e');
      return false;
    }
  }

  Future<bool> resetToDefaults() async {
    if (_prefs == null) return false;

    try {
      await _prefs!.clear();
      return true;
    } catch (e) {
      print('Ошибка сброса настроек: $e');
      return false;
    }
  }

  Future<bool> backupSettings() async {
    try {
      final settings = await exportSettings();
      final json = jsonEncode(settings);
      return await setSetting('settings_backup', json);
    } catch (e) {
      print('Ошибка резервного копирования настроек: $e');
      return false;
    }
  }

  Future<bool> restoreSettings() async {
    try {
      final backup = getSetting<String>('settings_backup', '');
      if (backup == null || backup.isEmpty) return false;

      final settings = jsonDecode(backup) as Map<String, dynamic>;
      return await importSettings(settings);
    } catch (e) {
      print('Ошибка восстановления настроек: $e');
      return false;
    }
  }
}
