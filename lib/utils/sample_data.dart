import '../models/thermal_data.dart';
import '../models/verification_record.dart';
import '../models/treatment_plan.dart';

class SampleData {
  static List<ThermalData> getSampleThermalData() {
    return [
      ThermalData(
        id: '1',
        latitude: 55.7558,
        longitude: 37.6176,
        temperature: 22.5,
        ndvi: 0.65,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        imagePath: '/storage/emulated/0/DCIM/DJI_001.jpg',
        rjpegPath: '/storage/emulated/0/DCIM/DJI_001_R.JPG',
        zone: TemperatureZone.normal,
        verificationStatus: VerificationStatus.pending,
        notes: 'Нормальная зона',
      ),
      ThermalData(
        id: '2',
        latitude: 55.7560,
        longitude: 37.6178,
        temperature: 25.2,
        ndvi: 0.45,
        timestamp: DateTime.now().subtract(
          const Duration(hours: 1, minutes: 30),
        ),
        imagePath: '/storage/emulated/0/DCIM/DJI_002.jpg',
        rjpegPath: '/storage/emulated/0/DCIM/DJI_002_R.JPG',
        zone: TemperatureZone.highAnomaly,
        verificationStatus: VerificationStatus.pending,
        notes: 'Возможная аномалия +2.7°C',
      ),
      ThermalData(
        id: '3',
        latitude: 55.7555,
        longitude: 37.6172,
        temperature: 19.8,
        ndvi: 0.72,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        imagePath: '/storage/emulated/0/DCIM/DJI_003.jpg',
        rjpegPath: '/storage/emulated/0/DCIM/DJI_003_R.JPG',
        zone: TemperatureZone.lowAnomaly,
        verificationStatus: VerificationStatus.verified,
        notes: 'Низкая температура -2.2°C',
      ),
      ThermalData(
        id: '4',
        latitude: 55.7565,
        longitude: 37.6180,
        temperature: 28.1,
        ndvi: 0.32,
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        imagePath: '/storage/emulated/0/DCIM/DJI_004.jpg',
        rjpegPath: '/storage/emulated/0/DCIM/DJI_004_R.JPG',
        zone: TemperatureZone.criticalHigh,
        verificationStatus: VerificationStatus.pending,
        notes: 'Критически высокая температура +5.6°C',
      ),
      ThermalData(
        id: '5',
        latitude: 55.7550,
        longitude: 37.6170,
        temperature: 21.9,
        ndvi: 0.68,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        imagePath: '/storage/emulated/0/DCIM/DJI_005.jpg',
        rjpegPath: '/storage/emulated/0/DCIM/DJI_005_R.JPG',
        zone: TemperatureZone.normal,
        verificationStatus: VerificationStatus.verified,
        notes: 'Нормальная зона',
      ),
    ];
  }

  static List<VerificationRecord> getSampleVerificationRecords() {
    return [
      VerificationRecord(
        id: 'v1',
        thermalDataId: '3',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        groundTemperature: 19.5,
        groundPhotoPath: '/storage/emulated/0/DCIM/ground_001.jpg',
        notes: 'Подтверждена низкая температура почвы',
        result: VerificationResult.confirmed,
        operatorName: 'Иванов И.И.',
        gpsAccuracy: 3.2,
      ),
      VerificationRecord(
        id: 'v2',
        thermalDataId: '5',
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        groundTemperature: 22.1,
        groundPhotoPath: '/storage/emulated/0/DCIM/ground_002.jpg',
        notes: 'Нормальные условия',
        result: VerificationResult.noAction,
        operatorName: 'Петров П.П.',
        gpsAccuracy: 2.8,
      ),
    ];
  }

  static List<TreatmentPlan> getSampleTreatmentPlans() {
    return [
      TreatmentPlan(
        id: 'p1',
        name: 'Обработка поля №1 - Весна 2024',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        scheduledDate: DateTime.now().add(const Duration(days: 2)),
        status: TreatmentStatus.scheduled,
        zones: [
          TreatmentZone(
            id: 'z1',
            name: 'Зона высокой аномалии',
            coordinates: [LatLng(latitude: 55.7560, longitude: 37.6178)],
            treatmentType: TreatmentType.biopreparation,
            dosage: 200.0,
            dosageUnit: 'мл/га',
            productName: 'Bacillus thuringiensis',
            notes: 'Обработка против вредителей',
            priority: Priority.high,
            area: 2.5,
          ),
          TreatmentZone(
            id: 'z2',
            name: 'Зона критической аномалии',
            coordinates: [LatLng(latitude: 55.7565, longitude: 37.6180)],
            treatmentType: TreatmentType.phytophage,
            dosage: 500.0,
            dosageUnit: 'шт/га',
            productName: 'Трихограммы',
            notes: 'Срочная обработка',
            priority: Priority.critical,
            area: 1.8,
          ),
        ],
        notes: 'План обработки на основе тепловизионного анализа',
        operatorName: 'Сидоров С.С.',
      ),
      TreatmentPlan(
        id: 'p2',
        name: 'Профилактическая обработка',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        scheduledDate: DateTime.now().add(const Duration(days: 5)),
        status: TreatmentStatus.draft,
        zones: [
          TreatmentZone(
            id: 'z3',
            name: 'Нормальные зоны',
            coordinates: [
              LatLng(latitude: 55.7558, longitude: 37.6176),
              LatLng(latitude: 55.7550, longitude: 37.6170),
            ],
            treatmentType: TreatmentType.preventive,
            dosage: 50.0,
            dosageUnit: 'мл/га',
            productName: 'Профилактический препарат',
            notes: 'Профилактическая обработка',
            priority: Priority.low,
            area: 5.2,
          ),
        ],
        notes: 'Профилактические мероприятия',
        operatorName: 'Козлов К.К.',
      ),
    ];
  }

  static Map<String, dynamic> getSampleStatistics() {
    return {
      'thermal_data': {
        'total': 5,
        'normal': 2,
        'high_anomaly': 1,
        'low_anomaly': 1,
        'critical_high': 1,
        'critical_low': 0,
      },
      'verification': {
        'total': 2,
        'confirmed': 1,
        'false_positive': 0,
        'needs_treatment': 0,
        'preventive_treatment': 0,
        'no_action': 1,
      },
      'treatment_plans': {
        'total': 2,
        'draft': 1,
        'scheduled': 1,
        'in_progress': 0,
        'completed': 0,
        'cancelled': 0,
      },
    };
  }
}
