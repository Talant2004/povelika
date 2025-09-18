import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/treatment_plan.dart';
import '../models/thermal_data.dart';

class TreatmentPlanningScreen extends StatefulWidget {
  const TreatmentPlanningScreen({super.key});

  @override
  State<TreatmentPlanningScreen> createState() =>
      _TreatmentPlanningScreenState();
}

class _TreatmentPlanningScreenState extends State<TreatmentPlanningScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<TreatmentPlan> _treatmentPlans = [];
  List<ThermalData> _thermalData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final plans = await _databaseService.getAllTreatmentPlans();
      final thermalData = await _databaseService.getAllThermalData();
      setState(() {
        _treatmentPlans = plans;
        _thermalData = thermalData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка загрузки данных: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Планирование обработок'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreatePlanDialog,
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _treatmentPlans.isEmpty
          ? _buildEmptyState()
          : _buildPlansList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.agriculture, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Нет планов обработок',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Создайте новый план на основе тепловых данных',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _showCreatePlanDialog,
            icon: const Icon(Icons.add),
            label: const Text('Создать план'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlansList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _treatmentPlans.length,
      itemBuilder: (context, index) {
        final plan = _treatmentPlans[index];
        return _buildPlanCard(plan);
      },
    );
  }

  Widget _buildPlanCard(TreatmentPlan plan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      child: InkWell(
        onTap: () => _showPlanDetails(plan),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(plan.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      plan.status.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Создан: ${plan.createdAt.day}.${plan.createdAt.month}.${plan.createdAt.year}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              if (plan.scheduledDate != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Запланирован: ${plan.scheduledDate!.day}.${plan.scheduledDate!.month}.${plan.scheduledDate!.year}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${plan.zones.length} зон обработки',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              if (plan.notes != null) ...[
                const SizedBox(height: 8),
                Text(
                  plan.notes!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(TreatmentStatus status) {
    switch (status) {
      case TreatmentStatus.draft:
        return Colors.grey;
      case TreatmentStatus.scheduled:
        return Colors.blue;
      case TreatmentStatus.inProgress:
        return Colors.orange;
      case TreatmentStatus.completed:
        return Colors.green;
      case TreatmentStatus.cancelled:
        return Colors.red;
    }
  }

  void _showCreatePlanDialog() {
    showDialog(
      context: context,
      builder: (context) => CreatePlanDialog(
        thermalData: _thermalData,
        onPlanCreated: (plan) async {
          try {
            await _databaseService.insertTreatmentPlan(plan);
            await _loadData();
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('План создан')));
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ошибка создания плана: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _showPlanDetails(TreatmentPlan plan) {
    showDialog(
      context: context,
      builder: (context) => PlanDetailsDialog(plan: plan),
    );
  }
}

class CreatePlanDialog extends StatefulWidget {
  final List<ThermalData> thermalData;
  final Function(TreatmentPlan) onPlanCreated;

  const CreatePlanDialog({
    super.key,
    required this.thermalData,
    required this.onPlanCreated,
  });

  @override
  State<CreatePlanDialog> createState() => _CreatePlanDialogState();
}

class _CreatePlanDialogState extends State<CreatePlanDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final _operatorNameController = TextEditingController();
  DateTime? _scheduledDate;
  List<ThermalData> _selectedData = [];

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    _operatorNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Создать план обработки'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Название плана',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Введите название плана';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _operatorNameController,
                  decoration: const InputDecoration(
                    labelText: 'Имя оператора',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _selectScheduledDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Запланированная дата',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _scheduledDate != null
                          ? '${_scheduledDate!.day}.${_scheduledDate!.month}.${_scheduledDate!.year}'
                          : 'Выберите дату',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Заметки',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Выберите тепловые данные для обработки:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    itemCount: widget.thermalData.length,
                    itemBuilder: (context, index) {
                      final data = widget.thermalData[index];
                      final isSelected = _selectedData.contains(data);

                      return CheckboxListTile(
                        title: Text('${data.temperature.toStringAsFixed(1)}°C'),
                        subtitle: Text(data.zone.displayName),
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _selectedData.add(data);
                            } else {
                              _selectedData.remove(data);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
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
        ElevatedButton(onPressed: _createPlan, child: const Text('Создать')),
      ],
    );
  }

  void _selectScheduledDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _scheduledDate = date;
      });
    }
  }

  void _createPlan() {
    if (_formKey.currentState!.validate() && _selectedData.isNotEmpty) {
      final zones = _selectedData.map((data) {
        return TreatmentZone(
          id: DateTime.now().millisecondsSinceEpoch.toString() + data.id,
          name: 'Зона ${data.temperature.toStringAsFixed(1)}°C',
          coordinates: [
            LatLng(latitude: data.latitude, longitude: data.longitude),
          ],
          treatmentType: _getTreatmentTypeForZone(data.zone),
          dosage: _getDosageForZone(data.zone),
          dosageUnit: 'мл/га',
          priority: _getPriorityForZone(data.zone),
          area: 1.0, // Упрощенное значение
        );
      }).toList();

      final plan = TreatmentPlan(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        createdAt: DateTime.now(),
        scheduledDate: _scheduledDate,
        status: TreatmentStatus.draft,
        zones: zones,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        operatorName: _operatorNameController.text.isNotEmpty
            ? _operatorNameController.text
            : null,
      );

      widget.onPlanCreated(plan);
      Navigator.pop(context);
    } else if (_selectedData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите хотя бы одну зону для обработки'),
        ),
      );
    }
  }

  TreatmentType _getTreatmentTypeForZone(TemperatureZone zone) {
    switch (zone) {
      case TemperatureZone.highAnomaly:
      case TemperatureZone.criticalHigh:
        return TreatmentType.biopreparation;
      case TemperatureZone.lowAnomaly:
        return TreatmentType.preventive;
      case TemperatureZone.criticalLow:
        return TreatmentType.fertilizer;
      case TemperatureZone.normal:
        return TreatmentType.preventive;
    }
  }

  double _getDosageForZone(TemperatureZone zone) {
    switch (zone) {
      case TemperatureZone.highAnomaly:
        return 200.0;
      case TemperatureZone.criticalHigh:
        return 500.0;
      case TemperatureZone.lowAnomaly:
        return 100.0;
      case TemperatureZone.criticalLow:
        return 300.0;
      case TemperatureZone.normal:
        return 50.0;
    }
  }

  Priority _getPriorityForZone(TemperatureZone zone) {
    switch (zone) {
      case TemperatureZone.criticalHigh:
        return Priority.critical;
      case TemperatureZone.highAnomaly:
        return Priority.high;
      case TemperatureZone.criticalLow:
        return Priority.medium;
      case TemperatureZone.lowAnomaly:
        return Priority.low;
      case TemperatureZone.normal:
        return Priority.low;
    }
  }
}

class PlanDetailsDialog extends StatelessWidget {
  final TreatmentPlan plan;

  const PlanDetailsDialog({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(plan.name),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Статус', plan.status.displayName),
              _buildDetailRow(
                'Создан',
                '${plan.createdAt.day}.${plan.createdAt.month}.${plan.createdAt.year}',
              ),
              if (plan.scheduledDate != null)
                _buildDetailRow(
                  'Запланирован',
                  '${plan.scheduledDate!.day}.${plan.scheduledDate!.month}.${plan.scheduledDate!.year}',
                ),
              if (plan.operatorName != null)
                _buildDetailRow('Оператор', plan.operatorName!),
              _buildDetailRow('Количество зон', '${plan.zones.length}'),
              if (plan.notes != null) ...[
                const SizedBox(height: 8),
                const Text(
                  'Заметки:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(plan.notes!),
              ],
              const SizedBox(height: 16),
              const Text(
                'Зоны обработки:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...plan.zones
                  .map(
                    (zone) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              zone.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            _buildDetailRow(
                              'Тип',
                              zone.treatmentType.displayName,
                            ),
                            _buildDetailRow(
                              'Дозировка',
                              '${zone.dosage} ${zone.dosageUnit}',
                            ),
                            _buildDetailRow(
                              'Приоритет',
                              zone.priority.displayName,
                            ),
                            _buildDetailRow('Площадь', '${zone.area} га'),
                            if (zone.productName != null)
                              _buildDetailRow('Продукт', zone.productName!),
                            if (zone.notes != null)
                              _buildDetailRow('Заметки', zone.notes!),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Закрыть'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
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
