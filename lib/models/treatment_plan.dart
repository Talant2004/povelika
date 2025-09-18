import 'package:json_annotation/json_annotation.dart';

part 'treatment_plan.g.dart';

@JsonSerializable()
class TreatmentPlan {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime? scheduledDate;
  final TreatmentStatus status;
  final List<TreatmentZone> zones;
  final String? notes;
  final String? operatorName;

  const TreatmentPlan({
    required this.id,
    required this.name,
    required this.createdAt,
    this.scheduledDate,
    required this.status,
    required this.zones,
    this.notes,
    this.operatorName,
  });

  factory TreatmentPlan.fromJson(Map<String, dynamic> json) =>
      _$TreatmentPlanFromJson(json);
  Map<String, dynamic> toJson() => _$TreatmentPlanToJson(this);

  TreatmentPlan copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? scheduledDate,
    TreatmentStatus? status,
    List<TreatmentZone>? zones,
    String? notes,
    String? operatorName,
  }) {
    return TreatmentPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      status: status ?? this.status,
      zones: zones ?? this.zones,
      notes: notes ?? this.notes,
      operatorName: operatorName ?? this.operatorName,
    );
  }
}

@JsonSerializable()
class TreatmentZone {
  final String id;
  final String name;
  final List<LatLng> coordinates;
  final TreatmentType treatmentType;
  final double dosage;
  final String dosageUnit;
  final String? productName;
  final String? notes;
  final Priority priority;
  final double area; // in hectares

  const TreatmentZone({
    required this.id,
    required this.name,
    required this.coordinates,
    required this.treatmentType,
    required this.dosage,
    required this.dosageUnit,
    this.productName,
    this.notes,
    required this.priority,
    required this.area,
  });

  factory TreatmentZone.fromJson(Map<String, dynamic> json) =>
      _$TreatmentZoneFromJson(json);
  Map<String, dynamic> toJson() => _$TreatmentZoneToJson(this);
}

@JsonSerializable()
class LatLng {
  final double latitude;
  final double longitude;

  const LatLng({required this.latitude, required this.longitude});

  factory LatLng.fromJson(Map<String, dynamic> json) => _$LatLngFromJson(json);
  Map<String, dynamic> toJson() => _$LatLngToJson(this);
}

enum TreatmentStatus { draft, scheduled, inProgress, completed, cancelled }

enum TreatmentType {
  biopreparation,
  phytophage,
  fungicide,
  insecticide,
  fertilizer,
  preventive,
}

enum Priority { low, medium, high, critical }

extension TreatmentStatusExtension on TreatmentStatus {
  String get displayName {
    switch (this) {
      case TreatmentStatus.draft:
        return 'Черновик';
      case TreatmentStatus.scheduled:
        return 'Запланировано';
      case TreatmentStatus.inProgress:
        return 'В процессе';
      case TreatmentStatus.completed:
        return 'Завершено';
      case TreatmentStatus.cancelled:
        return 'Отменено';
    }
  }
}

extension TreatmentTypeExtension on TreatmentType {
  String get displayName {
    switch (this) {
      case TreatmentType.biopreparation:
        return 'Биопрепарат';
      case TreatmentType.phytophage:
        return 'Фитофаг';
      case TreatmentType.fungicide:
        return 'Фунгицид';
      case TreatmentType.insecticide:
        return 'Инсектицид';
      case TreatmentType.fertilizer:
        return 'Удобрение';
      case TreatmentType.preventive:
        return 'Профилактика';
    }
  }

  String get description {
    switch (this) {
      case TreatmentType.biopreparation:
        return 'Биологические препараты для борьбы с вредителями';
      case TreatmentType.phytophage:
        return 'Полезные насекомые (трихограммы, энтомофаги)';
      case TreatmentType.fungicide:
        return 'Препараты против грибковых заболеваний';
      case TreatmentType.insecticide:
        return 'Препараты против насекомых-вредителей';
      case TreatmentType.fertilizer:
        return 'Удобрения для улучшения состояния растений';
      case TreatmentType.preventive:
        return 'Профилактические мероприятия';
    }
  }
}

extension PriorityExtension on Priority {
  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Низкий';
      case Priority.medium:
        return 'Средний';
      case Priority.high:
        return 'Высокий';
      case Priority.critical:
        return 'Критический';
    }
  }

  String get colorCode {
    switch (this) {
      case Priority.low:
        return '#4CAF50'; // Green
      case Priority.medium:
        return '#FF9800'; // Orange
      case Priority.high:
        return '#FF5722'; // Deep Orange
      case Priority.critical:
        return '#F44336'; // Red
    }
  }
}
