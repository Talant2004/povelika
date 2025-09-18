import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../services/database_service.dart';
import '../services/file_service.dart';
import '../services/export_service.dart';
import '../services/thermal_analysis_service.dart';
import '../models/thermal_data.dart';
import 'thermal_map_screen.dart';
import 'satellite_map_screen.dart';
import 'verification_screen.dart';
import 'treatment_planning_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final FileService _fileService = FileService();
  final ExportService _exportService = ExportService();
  final ThermalAnalysisService _thermalAnalysisService =
      ThermalAnalysisService();
  final Logger _logger = Logger();
  Map<String, int> _statistics = {};
  late ScaffoldMessengerState _scaffoldMessengerState;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessengerState = ScaffoldMessenger.of(context);
    _loadStatistics();
    _loadMLModel();
  }

  /// Загружает TFLite модель при запуске приложения
  Future<void> _loadMLModel() async {
    try {
      _logger.i('Загружаем ML модель для анализа повилики...');
      await _thermalAnalysisService.loadModel();
      _logger.i('✅ ML модель загружена успешно');
    } catch (e) {
      _logger.w('⚠️ Ошибка загрузки ML модели: $e');
    }
  }

  Future<void> _loadStatistics() async {
    try {
      _logger.i('Загружаем статистику...');
      final stats = await _databaseService.getGeneralStatistics();
      _logger.i('Получена статистика: $stats');
      if (mounted) {
        setState(() {
          _statistics = stats;
        });
        _logger.i('Статистика обновлена в UI: $_statistics');
      }
    } catch (e) {
      _logger.e('Ошибка загрузки статистики: $e');
      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки статистики: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Povelika'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _showClearDatabaseDialog,
            tooltip: 'Очистить базу данных',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatistics,
            tooltip: 'Обновить статистику',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () => _showExportDialog(),
            backgroundColor: Colors.blue[700],
            heroTag: "export",
            child: const Icon(Icons.download, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: () => _showImportDialog(),
            backgroundColor: Colors.green[700],
            heroTag: "import",
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatisticsCard(),
          const SizedBox(height: 20),
          _buildQuickActions(),
          const SizedBox(height: 20),
          _buildNavigationCards(),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Статистика',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Всего точек',
                  '${_statistics['total'] ?? 0}',
                  Icons.location_on,
                  Colors.blue,
                ),
                _buildStatItem(
                  'Аномалии',
                  '${_statistics['anomalies'] ?? 0}',
                  Icons.warning,
                  Colors.orange,
                ),
                _buildStatItem(
                  'Проверено',
                  '${_statistics['verified'] ?? 0}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Быстрые действия',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    'Импорт данных',
                    Icons.upload,
                    Colors.blue,
                    () => _showImportDialog(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildQuickActionButton(
                    'Экспорт данных',
                    Icons.download,
                    Colors.green,
                    () => _showExportDialog(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Навигация',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildNavigationCard(
          'Тепловая карта',
          'Просмотр тепловых данных на карте',
          Icons.map,
          Colors.red,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ThermalMapScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildNavigationCard(
          'Спутниковая карта',
          'Просмотр данных на спутниковых снимках',
          Icons.satellite,
          Colors.blue,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SatelliteMapScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildNavigationCard(
          'Верификация',
          'Проверка и подтверждение данных',
          Icons.verified,
          Colors.orange,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VerificationScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildNavigationCard(
          'Планирование обработки',
          'Создание планов обработки полей',
          Icons.agriculture,
          Colors.green,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TreatmentPlanningScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Импорт данных'),
        content: const Text('Выберите тип данных для импорта:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _importTjpegFiles();
            },
            child: const Text('T-JPEG файлы'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _importThermalData();
            },
            child: const Text('Тепловые данные'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
        ],
      ),
    );
  }

  Future<void> _importTjpegFiles() async {
    try {
      _logger.i('Начало импорта T-JPEG файлов');

      final filePaths = await _fileService.pickTjpegFiles(allowMultiple: true);

      if (filePaths == null || filePaths.isEmpty) {
        if (mounted) {
          _scaffoldMessengerState.showSnackBar(
            const SnackBar(content: Text('Файлы не выбраны')),
          );
        }
        _logger.w('T-JPEG файлы не выбраны для импорта');
        return;
      }

      final thermalFiles = filePaths
          .where((path) => path.contains('_T.'))
          .toList();

      if (thermalFiles.isEmpty) {
        if (mounted) {
          _scaffoldMessengerState.showSnackBar(
            const SnackBar(
              content: Text('Не найдено тепловизионных файлов (_T.JPG)'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final importDialog = _ImportProgressDialog(
        totalFiles: thermalFiles.length,
        onCancel: () {
          _logger.i('Импорт T-JPEG отменён пользователем');
        },
      );

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => importDialog,
        );
      }

      final thermalDataList = await _fileService.importTjpegFiles(thermalFiles);

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      for (final thermalData in thermalDataList) {
        try {
          await _databaseService.insertThermalData(thermalData);
        } catch (e) {
          _logger.e('Ошибка сохранения thermalData ${thermalData.id}: $e');
        }
      }

      await _loadStatistics();

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text(
              '✅ Найдено ${thermalDataList.length} зон с подозрением на повилику!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
      _logger.i(
        'Импорт T-JPEG завершён: ${thermalDataList.length} зон повилики',
      );
    } catch (e) {
      _logger.e('Ошибка импорта T-JPEG: $e');
      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка импорта T-JPEG: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _importThermalData() async {
    try {
      _logger.i('Начало импорта тепловых данных');

      final filePaths = await _fileService.pickFiles(
        allowedExtensions: ['json', 'csv'],
        allowMultiple: true,
      );

      if (filePaths == null || filePaths.isEmpty) {
        if (mounted) {
          _scaffoldMessengerState.showSnackBar(
            const SnackBar(content: Text('Файлы не выбраны')),
          );
        }
        return;
      }

      // TODO: Реализовать импорт JSON/CSV файлов
      final thermalDataList = <ThermalData>[];

      for (final thermalData in thermalDataList) {
        try {
          await _databaseService.insertThermalData(thermalData);
        } catch (e) {
          _logger.e('Ошибка сохранения thermalData ${thermalData.id}: $e');
        }
      }

      await _loadStatistics();

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Импортировано ${thermalDataList.length} записей'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _logger.e('Ошибка импорта тепловых данных: $e');
      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка импорта: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showExportDialog() async {
    try {
      _logger.i('Показываем диалог экспорта');

      final allData = await _databaseService.getAllThermalData();

      if (allData.isEmpty) {
        if (mounted) {
          _scaffoldMessengerState.showSnackBar(
            const SnackBar(
              content: Text('Нет данных для экспорта'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => _ExportDialog(
            totalPoints: allData.length,
            onExport: (format) => _exportData(allData, format),
            onExportToFile: (format) => _exportToFile(allData, format),
          ),
        );
      }
    } catch (e) {
      _logger.e('Ошибка показа диалога экспорта: $e');
      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportData(List<ThermalData> data, ExportFormat format) async {
    try {
      _logger.i(
        'Начинаем экспорт ${data.length} точек в формате ${format.name}',
      );

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Показываем диалог выбора метода экспорта
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => _ExportMethodDialog(
            format: format,
            onShare: () => _exportAndShare(data, format),
            onSave: () => _exportToFile(data, format),
          ),
        );
      }
    } catch (e) {
      _logger.e('Ошибка экспорта: $e');

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _exportAndShare(
    List<ThermalData> data,
    ExportFormat format,
  ) async {
    try {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      await _exportService.exportAndShare(data, format);

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text(
              '✅ Экспорт завершён! ${data.length} точек в формате ${format.name}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      _logger.i('Экспорт завершён успешно');
    } catch (e) {
      _logger.e('Ошибка экспорта: $e');

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label: 'Альтернативный экспорт',
              textColor: Colors.white,
              onPressed: () => _exportWithSystemDialog(data, format),
            ),
          ),
        );
      }
    }
  }

  Future<void> _exportToFile(
    List<ThermalData> data,
    ExportFormat format,
  ) async {
    try {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      final filePath = await _exportService.exportToFile(data, format);

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('✅ Файл сохранён: $filePath'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }

      _logger.i('Файл сохранён: $filePath');
    } catch (e) {
      _logger.e('Ошибка сохранения файла: $e');

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка сохранения файла: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _exportWithSystemDialog(
    List<ThermalData> data,
    ExportFormat format,
  ) async {
    try {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      await _exportService.exportWithSystemDialog(data, format);

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text(
              '✅ Альтернативный экспорт завершён! ${data.length} точек в формате ${format.name}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      _logger.i('Альтернативный экспорт завершён успешно');
    } catch (e) {
      _logger.e('Ошибка альтернативного экспорта: $e');

      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка альтернативного экспорта: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  /// Показать диалог очистки базы данных
  Future<void> _showClearDatabaseDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Очистка базы данных'),
          ],
        ),
        content: const Text(
          'Вы уверены, что хотите удалить ВСЕ данные из базы?\n\n'
          'Это действие нельзя отменить!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Удалить всё'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _clearDatabase();
    }
  }

  /// Очистить базу данных
  Future<void> _clearDatabase() async {
    try {
      _logger.i('Начинаем очистку базы данных');

      // Показываем индикатор загрузки
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      await _databaseService.clearAllData();

      // Закрываем индикатор загрузки
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Обновляем статистику
      await _loadStatistics();

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          const SnackBar(
            content: Text('✅ База данных очищена успешно'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }

      _logger.i('База данных очищена успешно');
    } catch (e) {
      _logger.e('Ошибка очистки базы данных: $e');

      // Закрываем индикатор загрузки
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _scaffoldMessengerState.showSnackBar(
          SnackBar(
            content: Text('Ошибка очистки базы данных: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}

/// Диалог прогресса импорта
class _ImportProgressDialog extends StatefulWidget {
  final int totalFiles;
  final VoidCallback onCancel;

  const _ImportProgressDialog({
    required this.totalFiles,
    required this.onCancel,
  });

  @override
  State<_ImportProgressDialog> createState() => _ImportProgressDialogState();
}

class _ImportProgressDialogState extends State<_ImportProgressDialog> {
  int _currentFile = 0;
  String _currentFileName = '';

  void updateProgress(int current, String fileName) {
    if (mounted) {
      setState(() {
        _currentFile = current;
        _currentFileName = fileName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Импорт тепловых данных'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: _currentFile / widget.totalFiles,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          const SizedBox(height: 16),
          Text(
            'Обработано: $_currentFile из ${widget.totalFiles}',
            style: const TextStyle(fontSize: 14),
          ),
          if (_currentFileName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Файл: $_currentFileName',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onCancel();
            Navigator.of(context).pop();
          },
          child: const Text('Отмена'),
        ),
      ],
    );
  }
}

/// Диалог выбора формата экспорта
class _ExportDialog extends StatelessWidget {
  final int totalPoints;
  final Function(ExportFormat) onExport;
  final Function(ExportFormat) onExportToFile;

  const _ExportDialog({
    required this.totalPoints,
    required this.onExport,
    required this.onExportToFile,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.download, color: Colors.blue),
          SizedBox(width: 8),
          Text('Экспорт данных'),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Найдено $totalPoints точек повилики для экспорта',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              const Text(
                'Выберите формат экспорта:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...ExportFormat.values.map(
                (format) => _buildFormatOption(context, format),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
      ],
    );
  }

  Widget _buildFormatOption(BuildContext context, ExportFormat format) {
    IconData icon;
    Color color;

    switch (format) {
      case ExportFormat.csv:
        icon = Icons.table_chart;
        color = Colors.green;
        break;
      case ExportFormat.json:
        icon = Icons.code;
        color = Colors.orange;
        break;
      case ExportFormat.kml:
        icon = Icons.map;
        color = Colors.blue;
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(format.name),
        subtitle: Text(format.description),
        onTap: () {
          Navigator.of(context).pop();
          _showExportMethodDialog(context, format);
        },
      ),
    );
  }

  void _showExportMethodDialog(BuildContext context, ExportFormat format) {
    showDialog(
      context: context,
      builder: (context) => _ExportMethodDialog(
        format: format,
        onShare: () {
          Navigator.of(context).pop();
          onExport(format);
        },
        onSave: () {
          Navigator.of(context).pop();
          onExportToFile(format);
        },
      ),
    );
  }
}

/// Диалог выбора метода экспорта
class _ExportMethodDialog extends StatelessWidget {
  final ExportFormat format;
  final VoidCallback onShare;
  final VoidCallback onSave;

  const _ExportMethodDialog({
    required this.format,
    required this.onShare,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.download, color: Colors.blue),
          SizedBox(width: 8),
          Text('Способ экспорта'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Выберите способ экспорта для формата ${format.name}:',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.share, color: Colors.blue),
              title: const Text('Поделиться'),
              subtitle: const Text('Открыть диалог выбора приложения'),
              onTap: () {
                Navigator.of(context).pop();
                onShare();
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.save, color: Colors.green),
              title: const Text('Сохранить файл'),
              subtitle: const Text('Сохранить в папку Документы'),
              onTap: () {
                Navigator.of(context).pop();
                onSave();
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
      ],
    );
  }
}
