import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/database_service.dart';
import '../services/gps_calculation_service.dart' hide LatLng;
import '../models/thermal_data.dart';

class ThermalMapScreen extends StatefulWidget {
  const ThermalMapScreen({super.key});

  @override
  State<ThermalMapScreen> createState() => _ThermalMapScreenState();
}

class _ThermalMapScreenState extends State<ThermalMapScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final GpsCalculationService _gpsCalculationService = GpsCalculationService();
  List<ThermalData> _thermalData = [];
  bool _isLoading = true;
  String _selectedZone = 'all';
  double _minTemperature = 0;
  double _maxTemperature = 50;

  @override
  void initState() {
    super.initState();
    _loadThermalData();
  }

  Future<void> _loadThermalData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      print('Загружаем тепловые данные для карты...');
      final data = await _databaseService.getAllThermalData();
      print('Получено ${data.length} записей для карты');

      if (mounted) {
        setState(() {
          _thermalData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки тепловых данных для карты: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки данных: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Повторить',
              onPressed: _loadThermalData,
            ),
          ),
        );
      }
    }
  }

  List<ThermalData> get _filteredData {
    if (_selectedZone == 'all') {
      return _thermalData;
    }

    final zone = TemperatureZone.values.firstWhere(
      (z) => z.name == _selectedZone,
      orElse: () => TemperatureZone.normal,
    );

    return _thermalData.where((data) => data.zone == zone).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Тепловая карта'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadThermalData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(child: _buildMap()),
                _buildStatistics(),
              ],
            ),
    );
  }

  Widget _buildMap() {
    if (_filteredData.isEmpty) {
      return const Center(child: Text('Нет данных для отображения'));
    }

    // Вычисляем центр карты
    final center = _calculateMapCenter();

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            center: center,
            zoom: _calculateMapZoom(),
            minZoom: 8.0,
            maxZoom: 20.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.povelika',
            ),
            MarkerLayer(
              markers: _filteredData.map((data) {
                return Marker(
                  point: LatLng(data.latitude, data.longitude),
                  width: 50,
                  height: 50,
                  child: GestureDetector(
                    onTap: () => _showDataDetails(data),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _getMarkerColor(data),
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
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${data.temperature.toStringAsFixed(0)}°',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${data.latitude.toStringAsFixed(4)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    final stats = _getStatistics();

    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey[100],
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Всего точек', '${stats['totalPoints']}'),
              _buildStatItem('Аномалии', '${stats['anomalies']}'),
              _buildStatItem(
                'Средняя темп.',
                '${stats['avgTemp'].toStringAsFixed(1)}°C',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'GPS: ${stats['gpsInfo']}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  LatLng _calculateMapCenter() {
    final center = _gpsCalculationService.calculateMapCenter(_filteredData);
    return LatLng(center.latitude, center.longitude);
  }

  double _calculateMapZoom() {
    return _gpsCalculationService.calculateMapZoom(_filteredData);
  }

  Color _getMarkerColor(ThermalData data) {
    switch (data.zone) {
      case TemperatureZone.highAnomaly:
        return Colors.red;
      case TemperatureZone.criticalHigh:
        return Colors.purple;
      case TemperatureZone.criticalLow:
        return Colors.blue;
      case TemperatureZone.lowAnomaly:
        return Colors.orange;
      case TemperatureZone.normal:
        return Colors.green;
    }
  }

  Map<String, dynamic> _getStatistics() {
    if (_filteredData.isEmpty) {
      return {'anomalies': 0, 'avgTemp': 0.0, 'gpsInfo': 'Нет данных'};
    }

    final anomalies = _filteredData
        .where((data) => data.zone != TemperatureZone.normal)
        .length;

    final avgTemp =
        _filteredData.fold<double>(0.0, (sum, data) => sum + data.temperature) /
        _filteredData.length;

    // GPS информация
    final center = _calculateMapCenter();
    final gpsInfo =
        'Центр: ${center.latitude.toStringAsFixed(8)}, ${center.longitude.toStringAsFixed(8)}';

    return {
      'anomalies': anomalies,
      'avgTemp': avgTemp,
      'gpsInfo': gpsInfo,
      'totalPoints': _filteredData.length,
    };
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фильтр данных'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedZone,
              decoration: const InputDecoration(
                labelText: 'Температурная зона',
              ),
              items: [
                const DropdownMenuItem(value: 'all', child: Text('Все зоны')),
                ...TemperatureZone.values.map((zone) {
                  return DropdownMenuItem(
                    value: zone.name,
                    child: Text(zone.displayName),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedZone = value ?? 'all';
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Мин. температура',
                      suffixText: '°C',
                    ),
                    initialValue: _minTemperature.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _minTemperature = double.tryParse(value) ?? 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Макс. температура',
                      suffixText: '°C',
                    ),
                    initialValue: _maxTemperature.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _maxTemperature = double.tryParse(value) ?? 50;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {}); // Обновляем отображение
            },
            child: const Text('Применить'),
          ),
        ],
      ),
    );
  }

  void _showDataDetails(ThermalData data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Детали данных'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(
              'Температура',
              '${data.temperature.toStringAsFixed(1)}°C',
            ),
            _buildDetailRow(
              'Координаты',
              '${data.latitude.toStringAsFixed(8)}, ${data.longitude.toStringAsFixed(8)}',
            ),
            _buildDetailRow('Зона', data.zone.displayName),
            _buildDetailRow('Статус', data.verificationStatus.displayName),
            if (data.notes != null && data.notes!.contains('ML'))
              _buildDetailRow('ML-анализ', data.notes!),
            _buildDetailRow(
              'Время',
              '${data.timestamp.day}.${data.timestamp.month}.${data.timestamp.year} ${data.timestamp.hour}:${data.timestamp.minute}',
            ),
            if (data.ndvi != null)
              _buildDetailRow('NDVI', data.ndvi!.toStringAsFixed(3)),
            if (data.notes != null) _buildDetailRow('Заметки', data.notes!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Перейти к верификации
            },
            child: const Text('Верифицировать'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
