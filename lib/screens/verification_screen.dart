import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/thermal_data.dart';
import '../models/verification_record.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<ThermalData> _pendingData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingData();
  }

  Future<void> _loadPendingData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      print('Загружаем данные для верификации...');
      final allData = await _databaseService.getAllThermalData();
      print('Получено ${allData.length} записей для верификации');

      final pendingData = allData
          .where(
            (data) => data.verificationStatus == VerificationStatus.pending,
          )
          .toList();

      print('Найдено ${pendingData.length} записей ожидающих верификации');

      if (mounted) {
        setState(() {
          _pendingData = pendingData;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Ошибка загрузки данных для верификации: $e');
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
              onPressed: _loadPendingData,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Верификация данных'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPendingData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pendingData.isEmpty
          ? _buildEmptyState()
          : _buildDataList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Нет данных для верификации',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Все тепловые данные уже проверены',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildDataList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _pendingData.length,
      itemBuilder: (context, index) {
        final data = _pendingData[index];
        return _buildDataCard(data);
      },
    );
  }

  Widget _buildDataCard(ThermalData data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      child: InkWell(
        onTap: () => _showVerificationDialog(data),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Color(
                        int.parse(data.zone.colorCode.substring(1), radix: 16) +
                            0xFF000000,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      data.zone.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${data.temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${data.latitude.toStringAsFixed(6)}, ${data.longitude.toStringAsFixed(6)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  if (data.temperatureDifference != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.thermostat,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Разница: ${data.temperatureDifference!.toStringAsFixed(1)}°C',
                          style: TextStyle(
                            fontSize: 12,
                            color: data.temperatureDifference! > 0
                                ? Colors.red
                                : Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (data.x != null && data.y != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.crop_free,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Позиция: x=${data.x}, y=${data.y}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (data.notes != null && data.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.note, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Заметка: ${data.notes}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${data.timestamp.day}.${data.timestamp.month}.${data.timestamp.year} ${data.timestamp.hour}:${data.timestamp.minute}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              if (data.ndvi != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.eco, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'NDVI: ${data.ndvi!.toStringAsFixed(3)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showVerificationDialog(ThermalData data) {
    showDialog(
      context: context,
      builder: (context) => VerificationDialog(
        thermalData: data,
        onVerified: (record) async {
          try {
            await _databaseService.insertVerificationRecord(record);

            // Обновляем статус тепловых данных
            final updatedData = data.copyWith(
              verificationStatus: VerificationStatus.verified,
            );
            await _databaseService.updateThermalData(updatedData);

            // Обновляем список
            await _loadPendingData();

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Верификация сохранена')),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Ошибка сохранения: $e')));
            }
          }
        },
      ),
    );
  }
}

class VerificationDialog extends StatefulWidget {
  final ThermalData thermalData;
  final Function(VerificationRecord) onVerified;

  const VerificationDialog({
    super.key,
    required this.thermalData,
    required this.onVerified,
  });

  @override
  State<VerificationDialog> createState() => _VerificationDialogState();
}

class _VerificationDialogState extends State<VerificationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _groundTempController = TextEditingController();
  final _notesController = TextEditingController();
  final _operatorNameController = TextEditingController();
  VerificationResult _selectedResult = VerificationResult.confirmed;
  double _gpsAccuracy = 5.0;

  @override
  void dispose() {
    _groundTempController.dispose();
    _notesController.dispose();
    _operatorNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Верификация данных'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildThermalDataInfo(),
                const SizedBox(height: 16),
                _buildVerificationForm(),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: _submitVerification,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }

  Widget _buildThermalDataInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Тепловые данные',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Температура',
              '${widget.thermalData.temperature.toStringAsFixed(1)}°C',
            ),
            if (widget.thermalData.temperatureDifference != null)
              _buildInfoRow(
                'Разница температуры',
                '${widget.thermalData.temperatureDifference!.toStringAsFixed(1)}°C',
              ),
            _buildInfoRow('Зона', widget.thermalData.zone.displayName),
            _buildInfoRow(
              'Координаты',
              '${widget.thermalData.latitude.toStringAsFixed(6)}, ${widget.thermalData.longitude.toStringAsFixed(6)}',
            ),
            if (widget.thermalData.x != null && widget.thermalData.y != null)
              _buildInfoRow(
                'Позиция на изображении',
                'x=${widget.thermalData.x}, y=${widget.thermalData.y}',
              ),
            if (widget.thermalData.notes != null &&
                widget.thermalData.notes!.isNotEmpty)
              _buildInfoRow('Заметка', widget.thermalData.notes!),
            if (widget.thermalData.ndvi != null)
              _buildInfoRow(
                'NDVI',
                widget.thermalData.ndvi!.toStringAsFixed(3),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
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

  Widget _buildVerificationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Наземная проверка',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _groundTempController,
          decoration: const InputDecoration(
            labelText: 'Температура на земле',
            suffixText: '°C',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Введите температуру';
            }
            if (double.tryParse(value) == null) {
              return 'Введите корректное число';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<VerificationResult>(
          value: _selectedResult,
          decoration: const InputDecoration(
            labelText: 'Результат проверки',
            border: OutlineInputBorder(),
          ),
          items: VerificationResult.values.map((result) {
            return DropdownMenuItem(
              value: result,
              child: Text(result.displayName),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedResult = value ?? VerificationResult.confirmed;
            });
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _operatorNameController,
          decoration: const InputDecoration(
            labelText: 'Имя оператора',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Заметки',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text('Точность GPS: '),
            Expanded(
              child: Slider(
                value: _gpsAccuracy,
                min: 1.0,
                max: 20.0,
                divisions: 19,
                label: '${_gpsAccuracy.toStringAsFixed(1)} м',
                onChanged: (value) {
                  setState(() {
                    _gpsAccuracy = value;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _submitVerification() {
    if (_formKey.currentState!.validate()) {
      final record = VerificationRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        thermalDataId: widget.thermalData.id,
        timestamp: DateTime.now(),
        groundTemperature: double.parse(_groundTempController.text),
        result: _selectedResult,
        operatorName: _operatorNameController.text.isNotEmpty
            ? _operatorNameController.text
            : null,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        gpsAccuracy: _gpsAccuracy,
      );

      widget.onVerified(record);
      Navigator.pop(context);
    }
  }
}
