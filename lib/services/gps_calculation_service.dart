import 'dart:math' as math;
import '../models/thermal_data.dart';
import '../services/thermal_analysis_service.dart';

class GpsCalculationService {
  static final GpsCalculationService _instance =
      GpsCalculationService._internal();
  factory GpsCalculationService() => _instance;
  GpsCalculationService._internal();

  // Параметры Mavic 3T тепловизора
  static const double horizontalFOV = 48.0; // Горизонтальный FOV в градусах
  static const double verticalFOV = 37.0; // Вертикальный FOV в градусах
  static const double imageWidth = 640.0; // Ширина T-JPEG
  static const double imageHeight = 512.0; // Высота T-JPEG

  // Константы для расчёта
  static const double earthRadius = 6371000.0; // Радиус Земли в метрах
  static const double degreesPerMeter =
      1.0 / 111320.0; // Примерно 1° = 111.32 км

  /// Рассчитывает GPS координаты для зоны на основе центра фото и смещения
  LatLng calculateZoneGps({
    required double centerLat,
    required double centerLon,
    required double altitude,
    required int zoneX,
    required int zoneY,
  }) {
    // Смещение от центра изображения в пикселях
    final deltaX = zoneX - (imageWidth / 2);
    final deltaY = zoneY - (imageHeight / 2);

    // Нормализованные координаты (-1 до 1)
    final normalizedX = deltaX / (imageWidth / 2);
    final normalizedY = deltaY / (imageHeight / 2);

    // Угловое смещение в градусах (правильная формула)
    final deltaLonDegrees = normalizedX * (horizontalFOV / 2);
    final deltaLatDegrees = normalizedY * (verticalFOV / 2);

    // Расстояние на земле в метрах
    final distanceLon = altitude * math.tan(deltaLonDegrees * math.pi / 180);
    final distanceLat = altitude * math.tan(deltaLatDegrees * math.pi / 180);

    // Смещение в градусах с учётом широты
    final deltaLon =
        distanceLon * degreesPerMeter / math.cos(centerLat * math.pi / 180);
    final deltaLat = distanceLat * degreesPerMeter;

    // Итоговые координаты зоны
    final zoneLat = centerLat + deltaLat;
    final zoneLon = centerLon + deltaLon;

    return LatLng(zoneLat, zoneLon);
  }

  /// Рассчитывает GPS координаты для всех зон в анализе
  List<ThermalData> calculateZonesGps({
    required String filePath,
    required double centerLat,
    required double centerLon,
    required double altitude,
    required List<TemperatureZoneAnalysis> zones,
  }) {
    final thermalDataList = <ThermalData>[];

    for (final zone in zones) {
      // Рассчитываем GPS координаты зоны
      final zoneGps = calculateZoneGps(
        centerLat: centerLat,
        centerLon: centerLon,
        altitude: altitude,
        zoneX: zone.x,
        zoneY: zone.y,
      );

      // Создаём ThermalData с реальными GPS координатами
      thermalDataList.add(
        ThermalData(
          id: '${filePath.split('/').last}_${zone.x}_${zone.y}',
          latitude: zoneGps.latitude,
          longitude: zoneGps.longitude,
          temperature: zone.temperature,
          temperatureDifference: zone.temperatureDifference,
          timestamp: DateTime.now(),
          imagePath: filePath,
          rjpegPath: filePath,
          zone: zone.zone,
          verificationStatus: VerificationStatus.pending,
          notes: zone.notes ?? 'Подозрение на повилику (кускуту)',
          x: zone.x,
          y: zone.y,
          width: zone.width,
          height: zone.height,
        ),
      );
    }

    return thermalDataList;
  }

  /// Рассчитывает центр карты на основе всех точек
  LatLng calculateMapCenter(List<ThermalData> data) {
    if (data.isEmpty) {
      // Координаты по умолчанию (Алматы, Казахстан)
      return const LatLng(43.2220, 76.8512);
    }

    final avgLat =
        data.map((d) => d.latitude).reduce((a, b) => a + b) / data.length;
    final avgLon =
        data.map((d) => d.longitude).reduce((a, b) => a + b) / data.length;

    return LatLng(avgLat, avgLon);
  }

  /// Рассчитывает зум карты на основе разброса точек
  double calculateMapZoom(List<ThermalData> data) {
    if (data.length < 2) return 15.0;

    double minLat = data.first.latitude;
    double maxLat = data.first.latitude;
    double minLon = data.first.longitude;
    double maxLon = data.first.longitude;

    for (final point in data) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLon = math.min(minLon, point.longitude);
      maxLon = math.max(maxLon, point.longitude);
    }

    final latDiff = maxLat - minLat;
    final lonDiff = maxLon - minLon;
    final maxDiff = math.max(latDiff, lonDiff);

    // Рассчитываем зум на основе разброса координат
    if (maxDiff > 0.1) return 10.0; // Очень широкий обзор
    if (maxDiff > 0.01) return 12.0; // Широкий обзор
    if (maxDiff > 0.001) return 15.0; // Средний обзор
    if (maxDiff > 0.0001) return 17.0; // Детальный обзор
    return 19.0; // Очень детальный обзор
  }

  /// Рассчитывает расстояние между двумя GPS точками в метрах
  double calculateDistance(LatLng point1, LatLng point2) {
    final lat1Rad = point1.latitude * math.pi / 180;
    final lat2Rad = point2.latitude * math.pi / 180;
    final deltaLatRad = (point2.latitude - point1.latitude) * math.pi / 180;
    final deltaLonRad = (point2.longitude - point1.longitude) * math.pi / 180;

    final a =
        math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLonRad / 2) *
            math.sin(deltaLonRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }
}

/// Класс для хранения GPS координат
class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);

  @override
  String toString() => 'LatLng($latitude, $longitude)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatLng &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;
}
