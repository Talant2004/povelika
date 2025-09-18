// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'treatment_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TreatmentPlan _$TreatmentPlanFromJson(Map<String, dynamic> json) =>
    TreatmentPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      scheduledDate: json['scheduledDate'] == null
          ? null
          : DateTime.parse(json['scheduledDate'] as String),
      status: $enumDecode(_$TreatmentStatusEnumMap, json['status']),
      zones: (json['zones'] as List<dynamic>)
          .map((e) => TreatmentZone.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
      operatorName: json['operatorName'] as String?,
    );

Map<String, dynamic> _$TreatmentPlanToJson(TreatmentPlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
      'scheduledDate': instance.scheduledDate?.toIso8601String(),
      'status': _$TreatmentStatusEnumMap[instance.status]!,
      'zones': instance.zones,
      'notes': instance.notes,
      'operatorName': instance.operatorName,
    };

const _$TreatmentStatusEnumMap = {
  TreatmentStatus.draft: 'draft',
  TreatmentStatus.scheduled: 'scheduled',
  TreatmentStatus.inProgress: 'inProgress',
  TreatmentStatus.completed: 'completed',
  TreatmentStatus.cancelled: 'cancelled',
};

TreatmentZone _$TreatmentZoneFromJson(Map<String, dynamic> json) =>
    TreatmentZone(
      id: json['id'] as String,
      name: json['name'] as String,
      coordinates: (json['coordinates'] as List<dynamic>)
          .map((e) => LatLng.fromJson(e as Map<String, dynamic>))
          .toList(),
      treatmentType: $enumDecode(_$TreatmentTypeEnumMap, json['treatmentType']),
      dosage: (json['dosage'] as num).toDouble(),
      dosageUnit: json['dosageUnit'] as String,
      productName: json['productName'] as String?,
      notes: json['notes'] as String?,
      priority: $enumDecode(_$PriorityEnumMap, json['priority']),
      area: (json['area'] as num).toDouble(),
    );

Map<String, dynamic> _$TreatmentZoneToJson(TreatmentZone instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'coordinates': instance.coordinates,
      'treatmentType': _$TreatmentTypeEnumMap[instance.treatmentType]!,
      'dosage': instance.dosage,
      'dosageUnit': instance.dosageUnit,
      'productName': instance.productName,
      'notes': instance.notes,
      'priority': _$PriorityEnumMap[instance.priority]!,
      'area': instance.area,
    };

const _$TreatmentTypeEnumMap = {
  TreatmentType.biopreparation: 'biopreparation',
  TreatmentType.phytophage: 'phytophage',
  TreatmentType.fungicide: 'fungicide',
  TreatmentType.insecticide: 'insecticide',
  TreatmentType.fertilizer: 'fertilizer',
  TreatmentType.preventive: 'preventive',
};

const _$PriorityEnumMap = {
  Priority.low: 'low',
  Priority.medium: 'medium',
  Priority.high: 'high',
  Priority.critical: 'critical',
};

LatLng _$LatLngFromJson(Map<String, dynamic> json) => LatLng(
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$LatLngToJson(LatLng instance) => <String, dynamic>{
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
