import 'dart:math';
import '../models/thermal_data.dart';
import '../models/verification_record.dart';
import '../models/treatment_plan.dart';
import 'constants.dart';

class DataUtils {
  /// Вычисляет расстояние между двумя точками в метрах
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371000; // Радиус Земли в метрах

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  /// Конвертирует градусы в радианы
  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  /// Вычисляет центр масс для списка точек
  static Map<String, double> calculateCenterOfMass(List<ThermalData> points) {
    if (points.isEmpty) {
      return {'latitude': 0.0, 'longitude': 0.0};
    }

    double totalLat = 0;
    double totalLon = 0;

    for (final point in points) {
      totalLat += point.latitude;
      totalLon += point.longitude;
    }

    return {
      'latitude': totalLat / points.length,
      'longitude': totalLon / points.length,
    };
  }

  /// Группирует тепловые данные по температурным зонам
  static Map<TemperatureZone, List<ThermalData>> groupByTemperatureZone(
    List<ThermalData> thermalData,
  ) {
    final Map<TemperatureZone, List<ThermalData>> grouped = {};

    for (final data in thermalData) {
      if (!grouped.containsKey(data.zone)) {
        grouped[data.zone] = [];
      }
      grouped[data.zone]!.add(data);
    }

    return grouped;
  }

  /// Фильтрует данные по радиусу от центральной точки
  static List<ThermalData> filterByRadius(
    List<ThermalData> thermalData,
    double centerLat,
    double centerLon,
    double radiusMeters,
  ) {
    return thermalData.where((data) {
      final distance = calculateDistance(
        centerLat,
        centerLon,
        data.latitude,
        data.longitude,
      );
      return distance <= radiusMeters;
    }).toList();
  }

  /// Вычисляет статистику по температурным данным
  static Map<String, dynamic> calculateThermalStatistics(
    List<ThermalData> thermalData,
  ) {
    if (thermalData.isEmpty) {
      return {
        'count': 0,
        'avgTemperature': 0.0,
        'minTemperature': 0.0,
        'maxTemperature': 0.0,
        'standardDeviation': 0.0,
        'zones': <String, int>{},
      };
    }

    final temperatures = thermalData.map((d) => d.temperature).toList();
    final avgTemp = temperatures.reduce((a, b) => a + b) / temperatures.length;
    final minTemp = temperatures.reduce(min);
    final maxTemp = temperatures.reduce(max);

    // Вычисляем стандартное отклонение
    final variance =
        temperatures.map((t) => pow(t - avgTemp, 2)).reduce((a, b) => a + b) /
        temperatures.length;
    final standardDeviation = sqrt(variance);

    // Группируем по зонам
    final zones = <String, int>{};
    for (final data in thermalData) {
      final zoneName = data.zone.name;
      zones[zoneName] = (zones[zoneName] ?? 0) + 1;
    }

    return {
      'count': thermalData.length,
      'avgTemperature': avgTemp,
      'minTemperature': minTemp,
      'maxTemperature': maxTemp,
      'standardDeviation': standardDeviation,
      'zones': zones,
    };
  }

  /// Вычисляет статистику по записям верификации
  static Map<String, dynamic> calculateVerificationStatistics(
    List<VerificationRecord> records,
  ) {
    if (records.isEmpty) {
      return {
        'count': 0,
        'results': <String, int>{},
        'avgGroundTemperature': 0.0,
        'avgGpsAccuracy': 0.0,
      };
    }

    final results = <String, int>{};
    double totalGroundTemp = 0;
    double totalGpsAccuracy = 0;
    int gpsAccuracyCount = 0;

    for (final record in records) {
      final resultName = record.result.name;
      results[resultName] = (results[resultName] ?? 0) + 1;

      totalGroundTemp += record.groundTemperature;

      if (record.gpsAccuracy != null) {
        totalGpsAccuracy += record.gpsAccuracy!;
        gpsAccuracyCount++;
      }
    }

    return {
      'count': records.length,
      'results': results,
      'avgGroundTemperature': totalGroundTemp / records.length,
      'avgGpsAccuracy': gpsAccuracyCount > 0
          ? totalGpsAccuracy / gpsAccuracyCount
          : 0.0,
    };
  }

  /// Вычисляет статистику по планам обработок
  static Map<String, dynamic> calculateTreatmentPlanStatistics(
    List<TreatmentPlan> plans,
  ) {
    if (plans.isEmpty) {
      return {
        'count': 0,
        'statuses': <String, int>{},
        'totalZones': 0,
        'totalArea': 0.0,
        'treatmentTypes': <String, int>{},
      };
    }

    final statuses = <String, int>{};
    final treatmentTypes = <String, int>{};
    int totalZones = 0;
    double totalArea = 0.0;

    for (final plan in plans) {
      final statusName = plan.status.name;
      statuses[statusName] = (statuses[statusName] ?? 0) + 1;

      totalZones += plan.zones.length;

      for (final zone in plan.zones) {
        totalArea += zone.area;

        final typeName = zone.treatmentType.name;
        treatmentTypes[typeName] = (treatmentTypes[typeName] ?? 0) + 1;
      }
    }

    return {
      'count': plans.length,
      'statuses': statuses,
      'totalZones': totalZones,
      'totalArea': totalArea,
      'treatmentTypes': treatmentTypes,
    };
  }

  /// Сортирует тепловые данные по приоритету
  static List<ThermalData> sortByPriority(List<ThermalData> thermalData) {
    final priorityOrder = {
      TemperatureZone.criticalHigh: 1,
      TemperatureZone.criticalLow: 2,
      TemperatureZone.highAnomaly: 3,
      TemperatureZone.lowAnomaly: 4,
      TemperatureZone.normal: 5,
    };

    thermalData.sort((a, b) {
      final priorityA = priorityOrder[a.zone] ?? 5;
      final priorityB = priorityOrder[b.zone] ?? 5;

      if (priorityA != priorityB) {
        return priorityA.compareTo(priorityB);
      }

      // Если приоритет одинаковый, сортируем по температуре
      return b.temperature.compareTo(a.temperature);
    });

    return thermalData;
  }

  /// Сортирует планы обработок по приоритету
  static List<TreatmentPlan> sortPlansByPriority(List<TreatmentPlan> plans) {
    final priorityOrder = {
      TreatmentStatus.inProgress: 1,
      TreatmentStatus.scheduled: 2,
      TreatmentStatus.draft: 3,
      TreatmentStatus.completed: 4,
      TreatmentStatus.cancelled: 5,
    };

    plans.sort((a, b) {
      final priorityA = priorityOrder[a.status] ?? 5;
      final priorityB = priorityOrder[b.status] ?? 5;

      if (priorityA != priorityB) {
        return priorityA.compareTo(priorityB);
      }

      // Если статус одинаковый, сортируем по дате создания
      return b.createdAt.compareTo(a.createdAt);
    });

    return plans;
  }

  /// Проверяет, находится ли точка в пределах полигона
  static bool isPointInPolygon(
    double lat,
    double lon,
    List<Map<String, double>> polygon,
  ) {
    bool inside = false;
    int j = polygon.length - 1;

    for (int i = 0; i < polygon.length; i++) {
      final xi = polygon[i]['latitude']!;
      final yi = polygon[i]['longitude']!;
      final xj = polygon[j]['latitude']!;
      final yj = polygon[j]['longitude']!;

      if (((yi > lon) != (yj > lon)) &&
          (lat < (xj - xi) * (lon - yi) / (yj - yi) + xi)) {
        inside = !inside;
      }
      j = i;
    }

    return inside;
  }

  /// Вычисляет площадь полигона в квадратных метрах
  static double calculatePolygonArea(List<Map<String, double>> polygon) {
    if (polygon.length < 3) return 0.0;

    double area = 0.0;
    const double earthRadius = 6371000; // Радиус Земли в метрах

    for (int i = 0; i < polygon.length; i++) {
      final j = (i + 1) % polygon.length;

      final lat1 = _degreesToRadians(polygon[i]['latitude']!);
      final lon1 = _degreesToRadians(polygon[i]['longitude']!);
      final lat2 = _degreesToRadians(polygon[j]['latitude']!);
      final lon2 = _degreesToRadians(polygon[j]['longitude']!);

      area += (lon2 - lon1) * (2 + sin(lat1) + sin(lat2));
    }

    area = area * earthRadius * earthRadius / 2;
    return area.abs();
  }

  /// Конвертирует площадь из квадратных метров в гектары
  static double squareMetersToHectares(double squareMeters) {
    return squareMeters / 10000;
  }

  /// Конвертирует площадь из гектаров в квадратные метры
  static double hectaresToSquareMeters(double hectares) {
    return hectares * 10000;
  }

  /// Форматирует температуру для отображения
  static String formatTemperature(double temperature) {
    return '${temperature.toStringAsFixed(1)}°C';
  }

  /// Форматирует координаты для отображения
  static String formatCoordinates(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }

  /// Форматирует площадь для отображения
  static String formatArea(double areaHectares) {
    if (areaHectares < 1.0) {
      final squareMeters = hectaresToSquareMeters(areaHectares);
      return '${squareMeters.toStringAsFixed(0)} м²';
    } else {
      return '${areaHectares.toStringAsFixed(2)} га';
    }
  }

  /// Форматирует расстояние для отображения
  static String formatDistance(double distanceMeters) {
    if (distanceMeters < 1000) {
      return '${distanceMeters.toStringAsFixed(0)} м';
    } else {
      final kilometers = distanceMeters / 1000;
      return '${kilometers.toStringAsFixed(2)} км';
    }
  }

  /// Форматирует время для отображения
  static String formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}.'
        '${dateTime.month.toString().padLeft(2, '0')}.'
        '${dateTime.year} '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// Форматирует дату для отображения
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  /// Проверяет, является ли температура аномальной
  static bool isTemperatureAnomalous(double temperature) {
    final diff = (temperature - AppConstants.baseTemperature).abs();
    return diff >= AppConstants.temperatureThreshold;
  }

  /// Проверяет, является ли температура критической
  static bool isTemperatureCritical(double temperature) {
    final diff = (temperature - AppConstants.baseTemperature).abs();
    return diff >= AppConstants.criticalTemperatureThreshold;
  }

  /// Получает рекомендуемую дозировку для типа обработки
  static double getRecommendedDosage(TreatmentType treatmentType) {
    switch (treatmentType) {
      case TreatmentType.biopreparation:
        return AppConstants.defaultBiopreparationDosage;
      case TreatmentType.phytophage:
        return AppConstants.defaultPhytophageDosage;
      case TreatmentType.fungicide:
        return AppConstants.defaultFungicideDosage;
      case TreatmentType.insecticide:
        return AppConstants.defaultInsecticideDosage;
      case TreatmentType.fertilizer:
        return AppConstants.defaultFertilizerDosage;
      case TreatmentType.preventive:
        return AppConstants.defaultPreventiveDosage;
    }
  }

  /// Получает рекомендуемую единицу измерения для типа обработки
  static String getRecommendedDosageUnit(TreatmentType treatmentType) {
    switch (treatmentType) {
      case TreatmentType.biopreparation:
      case TreatmentType.fungicide:
      case TreatmentType.insecticide:
      case TreatmentType.fertilizer:
      case TreatmentType.preventive:
        return AppConstants.dosageUnitMlPerHa;
      case TreatmentType.phytophage:
        return AppConstants.dosageUnitPcsPerHa;
    }
  }
}
