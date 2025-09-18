import 'package:json_annotation/json_annotation.dart';

part 'verification_record.g.dart';

@JsonSerializable()
class VerificationRecord {
  final String id;
  final String thermalDataId;
  final DateTime timestamp;
  final double groundTemperature;
  final String? groundPhotoPath;
  final String? notes;
  final VerificationResult result;
  final List<String> additionalPhotoPaths;
  final String? operatorName;
  final double? gpsAccuracy;

  const VerificationRecord({
    required this.id,
    required this.thermalDataId,
    required this.timestamp,
    required this.groundTemperature,
    this.groundPhotoPath,
    this.notes,
    required this.result,
    this.additionalPhotoPaths = const [],
    this.operatorName,
    this.gpsAccuracy,
  });

  factory VerificationRecord.fromJson(Map<String, dynamic> json) =>
      _$VerificationRecordFromJson(json);
  Map<String, dynamic> toJson() => _$VerificationRecordToJson(this);

  VerificationRecord copyWith({
    String? id,
    String? thermalDataId,
    DateTime? timestamp,
    double? groundTemperature,
    String? groundPhotoPath,
    String? notes,
    VerificationResult? result,
    List<String>? additionalPhotoPaths,
    String? operatorName,
    double? gpsAccuracy,
  }) {
    return VerificationRecord(
      id: id ?? this.id,
      thermalDataId: thermalDataId ?? this.thermalDataId,
      timestamp: timestamp ?? this.timestamp,
      groundTemperature: groundTemperature ?? this.groundTemperature,
      groundPhotoPath: groundPhotoPath ?? this.groundPhotoPath,
      notes: notes ?? this.notes,
      result: result ?? this.result,
      additionalPhotoPaths: additionalPhotoPaths ?? this.additionalPhotoPaths,
      operatorName: operatorName ?? this.operatorName,
      gpsAccuracy: gpsAccuracy ?? this.gpsAccuracy,
    );
  }
}

enum VerificationResult {
  confirmed,
  falsePositive,
  needsTreatment,
  preventiveTreatment,
  noAction,
}

extension VerificationResultExtension on VerificationResult {
  String get displayName {
    switch (this) {
      case VerificationResult.confirmed:
        return 'Подтверждено';
      case VerificationResult.falsePositive:
        return 'Ложное срабатывание';
      case VerificationResult.needsTreatment:
        return 'Требует обработки';
      case VerificationResult.preventiveTreatment:
        return 'Профилактическая обработка';
      case VerificationResult.noAction:
        return 'Действия не требуются';
    }
  }

  String get description {
    switch (this) {
      case VerificationResult.confirmed:
        return 'Аномалия подтверждена, требуется обработка';
      case VerificationResult.falsePositive:
        return 'Аномалия не подтверждена при наземной проверке';
      case VerificationResult.needsTreatment:
        return 'Обнаружены вредители/болезни, требуется срочная обработка';
      case VerificationResult.preventiveTreatment:
        return 'Профилактическая обработка для предотвращения проблем';
      case VerificationResult.noAction:
        return 'Проблем не обнаружено, дополнительных действий не требуется';
    }
  }
}
