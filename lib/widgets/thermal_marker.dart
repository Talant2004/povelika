import 'package:flutter/material.dart';
import '../models/thermal_data.dart';

class ThermalMarker extends StatelessWidget {
  final ThermalData thermalData;
  final VoidCallback? onTap;

  const ThermalMarker({super.key, required this.thermalData, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: _getZoneColor(),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _getTemperatureSymbol(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Color _getZoneColor() {
    return Color(
      int.parse(thermalData.zone.colorCode.substring(1), radix: 16) +
          0xFF000000,
    );
  }

  String _getTemperatureSymbol() {
    switch (thermalData.zone) {
      case TemperatureZone.normal:
        return 'N';
      case TemperatureZone.lowAnomaly:
        return 'L';
      case TemperatureZone.highAnomaly:
        return 'H';
      case TemperatureZone.criticalHigh:
        return 'C';
      case TemperatureZone.criticalLow:
        return 'F';
    }
  }
}
