import 'dart:convert';
import 'package:json_annotation/json_annotation.dart';

part 'thermal_data.g.dart';

@JsonSerializable()
class ThermalData {
  final String id;
  final double latitude;
  final double longitude;
  final double temperature;
  final double? temperatureDifference;
  final double? ndvi;
  final DateTime timestamp;
  final String imagePath;
  final String? rjpegPath;
  final TemperatureZone zone;
  final VerificationStatus verificationStatus;
  final String? notes;
  final List<String> photoPaths;
  final int? x;
  final int? y;
  final int? width;
  final int? height;

  const ThermalData({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.temperature,
    this.temperatureDifference,
    this.ndvi,
    required this.timestamp,
    required this.imagePath,
    this.rjpegPath,
    required this.zone,
    required this.verificationStatus,
    this.notes,
    this.photoPaths = const [],
    this.x,
    this.y,
    this.width,
    this.height,
  });

  factory ThermalData.fromJson(Map<String, dynamic> json) =>
      _$ThermalDataFromJson(json);
  Map<String, dynamic> toJson() => _$ThermalDataToJson(this);

  // Методы для работы с базой данных
  Map<String, dynamic> toDatabaseJson() {
    final json = toJson();
    // Конвертируем List<String> в JSON строку для SQLite
    json['photoPaths'] = json['photoPaths'] != null
        ? jsonEncode(json['photoPaths'])
        : null;
    return json;
  }

  factory ThermalData.fromDatabaseJson(Map<String, dynamic> json) {
    // Конвертируем JSON строку обратно в List<String>
    if (json['photoPaths'] != null && json['photoPaths'] is String) {
      json['photoPaths'] = jsonDecode(json['photoPaths']);
    }
    return ThermalData.fromJson(json);
  }

  ThermalData copyWith({
    String? id,
    double? latitude,
    double? longitude,
    double? temperature,
    double? temperatureDifference,
    double? ndvi,
    DateTime? timestamp,
    String? imagePath,
    String? rjpegPath,
    TemperatureZone? zone,
    VerificationStatus? verificationStatus,
    String? notes,
    List<String>? photoPaths,
    int? x,
    int? y,
    int? width,
    int? height,
  }) {
    return ThermalData(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      temperature: temperature ?? this.temperature,
      temperatureDifference:
          temperatureDifference ?? this.temperatureDifference,
      ndvi: ndvi ?? this.ndvi,
      timestamp: timestamp ?? this.timestamp,
      imagePath: imagePath ?? this.imagePath,
      rjpegPath: rjpegPath ?? this.rjpegPath,
      zone: zone ?? this.zone,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      notes: notes ?? this.notes,
      photoPaths: photoPaths ?? this.photoPaths,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}

enum TemperatureZone {
  normal,
  lowAnomaly, // -1 to -3°C
  highAnomaly, // +1 to +3°C
  criticalHigh, // > +3°C
  criticalLow, // < -3°C
}

enum VerificationStatus { pending, verified, falsePositive, needsAttention }

extension TemperatureZoneExtension on TemperatureZone {
  String get displayName {
    switch (this) {
      case TemperatureZone.normal:
        return 'Нормальная';
      case TemperatureZone.lowAnomaly:
        return 'Низкая аномалия (-1°C до -3°C)';
      case TemperatureZone.highAnomaly:
        return 'Высокая аномалия (+1°C до +3°C)';
      case TemperatureZone.criticalHigh:
        return 'Критически высокая (>+3°C)';
      case TemperatureZone.criticalLow:
        return 'Критически низкая (<-3°C)';
    }
  }

  String get colorCode {
    switch (this) {
      case TemperatureZone.normal:
        return '#4CAF50'; // Green
      case TemperatureZone.lowAnomaly:
        return '#2196F3'; // Blue
      case TemperatureZone.highAnomaly:
        return '#FF9800'; // Orange
      case TemperatureZone.criticalHigh:
        return '#F44336'; // Red
      case TemperatureZone.criticalLow:
        return '#9C27B0'; // Purple
    }
  }
}

extension VerificationStatusExtension on VerificationStatus {
  String get displayName {
    switch (this) {
      case VerificationStatus.pending:
        return 'Ожидает проверки';
      case VerificationStatus.verified:
        return 'Подтверждено';
      case VerificationStatus.falsePositive:
        return 'Ложное срабатывание';
      case VerificationStatus.needsAttention:
        return 'Требует внимания';
    }
  }
}
