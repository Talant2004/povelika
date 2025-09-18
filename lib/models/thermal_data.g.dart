// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'thermal_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ThermalData _$ThermalDataFromJson(Map<String, dynamic> json) => ThermalData(
  id: json['id'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  temperature: (json['temperature'] as num).toDouble(),
  temperatureDifference: (json['temperatureDifference'] as num?)?.toDouble(),
  ndvi: (json['ndvi'] as num?)?.toDouble(),
  timestamp: DateTime.parse(json['timestamp'] as String),
  imagePath: json['imagePath'] as String,
  rjpegPath: json['rjpegPath'] as String?,
  zone: $enumDecode(_$TemperatureZoneEnumMap, json['zone']),
  verificationStatus: $enumDecode(
    _$VerificationStatusEnumMap,
    json['verificationStatus'],
  ),
  notes: json['notes'] as String?,
  photoPaths:
      (json['photoPaths'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  x: (json['x'] as num?)?.toInt(),
  y: (json['y'] as num?)?.toInt(),
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
);

Map<String, dynamic> _$ThermalDataToJson(ThermalData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'temperature': instance.temperature,
      'temperatureDifference': instance.temperatureDifference,
      'ndvi': instance.ndvi,
      'timestamp': instance.timestamp.toIso8601String(),
      'imagePath': instance.imagePath,
      'rjpegPath': instance.rjpegPath,
      'zone': _$TemperatureZoneEnumMap[instance.zone]!,
      'verificationStatus':
          _$VerificationStatusEnumMap[instance.verificationStatus]!,
      'notes': instance.notes,
      'photoPaths': instance.photoPaths,
      'x': instance.x,
      'y': instance.y,
      'width': instance.width,
      'height': instance.height,
    };

const _$TemperatureZoneEnumMap = {
  TemperatureZone.normal: 'normal',
  TemperatureZone.lowAnomaly: 'lowAnomaly',
  TemperatureZone.highAnomaly: 'highAnomaly',
  TemperatureZone.criticalHigh: 'criticalHigh',
  TemperatureZone.criticalLow: 'criticalLow',
};

const _$VerificationStatusEnumMap = {
  VerificationStatus.pending: 'pending',
  VerificationStatus.verified: 'verified',
  VerificationStatus.falsePositive: 'falsePositive',
  VerificationStatus.needsAttention: 'needsAttention',
};
