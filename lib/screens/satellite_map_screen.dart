import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/database_service.dart';
import '../models/thermal_data.dart';
import '../widgets/thermal_marker.dart';

class SatelliteMapScreen extends StatefulWidget {
  const SatelliteMapScreen({super.key});

  @override
  State<SatelliteMapScreen> createState() => _SatelliteMapScreenState();
}

class _SatelliteMapScreenState extends State<SatelliteMapScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<ThermalData> _thermalData = [];
  bool _isLoading = true;
  Position? _currentPosition;
  final MapController _mapController = MapController();
  int _currentMapType = 0; // 0: спутник, 1: обычная карта, 2: гибридная

  @override
  void initState() {
    super.initState();
    _loadThermalData();
    _getCurrentLocation();
  }

  Future<void> _loadThermalData() async {
    try {
      final data = await _databaseService.getAllThermalData();
      if (mounted) {
        setState(() {
          _thermalData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки данных: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (mounted) {
        setState(() {
          _currentPosition = position;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка получения местоположения: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getMapTypeTitle()),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _goToCurrentLocation,
            tooltip: 'Моё местоположение',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadThermalData,
            tooltip: 'Обновить данные',
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services),
            onPressed: _removeDuplicates,
            tooltip: 'Удалить дубликаты',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildMap(),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleMapType,
        backgroundColor: Colors.blue[700],
        tooltip: 'Переключить тип карты',
        child: const Icon(Icons.layers, color: Colors.white),
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _getInitialCenter(),
        initialZoom: 15.0,
        minZoom: 5.0,
        maxZoom: 18.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        // Тайлы карты в зависимости от выбранного типа
        _buildTileLayer(),
        // Маркеры тепловых данных
        MarkerLayer(markers: _buildThermalMarkers()),
        // Маркер текущего местоположения
        if (_currentPosition != null)
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(
                  _currentPosition!.latitude,
                  _currentPosition!.longitude,
                ),
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  size: 30,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildTileLayer() {
    switch (_currentMapType) {
      case 0: // Спутник
        return TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.povelika.app',
          maxZoom: 18,
        );
      case 1: // Обычная карта
        return TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.povelika.app',
          maxZoom: 18,
        );
      case 2: // Гибридная (спутник + подписи)
        return TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.povelika.app',
          maxZoom: 18,
        );
      default:
        return TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.povelika.app',
          maxZoom: 18,
        );
    }
  }

  LatLng _getInitialCenter() {
    if (_currentPosition != null) {
      return LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
    }

    if (_thermalData.isNotEmpty) {
      final firstData = _thermalData.first;
      return LatLng(firstData.latitude, firstData.longitude);
    }

    // По умолчанию - центр России
    return const LatLng(55.7558, 37.6176);
  }

  List<Marker> _buildThermalMarkers() {
    // Группируем данные по координатам, чтобы избежать дублирования маркеров
    final Map<String, List<ThermalData>> groupedData = {};

    for (final data in _thermalData) {
      final key =
          '${data.latitude.toStringAsFixed(6)}_${data.longitude.toStringAsFixed(6)}';
      if (!groupedData.containsKey(key)) {
        groupedData[key] = [];
      }
      groupedData[key]!.add(data);
    }

    final markers = <Marker>[];

    groupedData.forEach((key, dataList) {
      // Если в одной точке несколько данных, показываем только первое
      final data = dataList.first;

      markers.add(
        Marker(
          point: LatLng(data.latitude, data.longitude),
          width: 30,
          height: 30,
          child: ThermalMarker(
            thermalData: data,
            onTap: () => _showThermalDataDetails(data),
          ),
        ),
      );

      // Если в одной точке несколько данных, добавляем информацию о количестве
      if (dataList.length > 1) {
        markers.add(
          Marker(
            point: LatLng(data.latitude, data.longitude),
            width: 50,
            height: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                '${dataList.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }
    });

    return markers;
  }

  void _showThermalDataDetails(ThermalData data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Детали тепловых данных'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${data.id}'),
            Text('Температура: ${data.temperature.toStringAsFixed(1)}°C'),
            Text('Широта: ${data.latitude.toStringAsFixed(6)}'),
            Text('Долгота: ${data.longitude.toStringAsFixed(6)}'),
            Text('Дата: ${data.timestamp}'),
            if (data.zone != TemperatureZone.normal)
              Text(
                '⚠️ ${data.zone.displayName}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _goToCurrentLocation() {
    if (_currentPosition != null) {
      _mapController.move(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        15.0,
      );
    }
  }

  String _getMapTypeTitle() {
    switch (_currentMapType) {
      case 0:
        return 'Спутниковая карта';
      case 1:
        return 'Обычная карта';
      case 2:
        return 'Гибридная карта';
      default:
        return 'Спутниковая карта';
    }
  }

  void _toggleMapType() {
    setState(() {
      _currentMapType = (_currentMapType + 1) % 3;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Переключено на: ${_getMapTypeTitle()}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _removeDuplicates() async {
    try {
      // Показываем диалог подтверждения
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Удалить дубликаты'),
          content: const Text(
            'Это действие удалит все дублированные записи из базы данных. '
            'Продолжить?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Удалить'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        // Показываем индикатор загрузки
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );

        final removedCount = await _databaseService
            .removeDuplicateThermalData();

        if (mounted) {
          Navigator.of(context).pop(); // Закрываем индикатор загрузки

          // Обновляем данные
          await _loadThermalData();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Удалено $removedCount дублированных записей'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Закрываем индикатор загрузки
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка удаления дубликатов: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
