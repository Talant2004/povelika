// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerificationRecord _$VerificationRecordFromJson(Map<String, dynamic> json) =>
    VerificationRecord(
      id: json['id'] as String,
      thermalDataId: json['thermalDataId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      groundTemperature: (json['groundTemperature'] as num).toDouble(),
      groundPhotoPath: json['groundPhotoPath'] as String?,
      notes: json['notes'] as String?,
      result: $enumDecode(_$VerificationResultEnumMap, json['result']),
      additionalPhotoPaths:
          (json['additionalPhotoPaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      operatorName: json['operatorName'] as String?,
      gpsAccuracy: (json['gpsAccuracy'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$VerificationRecordToJson(VerificationRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'thermalDataId': instance.thermalDataId,
      'timestamp': instance.timestamp.toIso8601String(),
      'groundTemperature': instance.groundTemperature,
      'groundPhotoPath': instance.groundPhotoPath,
      'notes': instance.notes,
      'result': _$VerificationResultEnumMap[instance.result]!,
      'additionalPhotoPaths': instance.additionalPhotoPaths,
      'operatorName': instance.operatorName,
      'gpsAccuracy': instance.gpsAccuracy,
    };

const _$VerificationResultEnumMap = {
  VerificationResult.confirmed: 'confirmed',
  VerificationResult.falsePositive: 'falsePositive',
  VerificationResult.needsTreatment: 'needsTreatment',
  VerificationResult.preventiveTreatment: 'preventiveTreatment',
  VerificationResult.noAction: 'noAction',
};
