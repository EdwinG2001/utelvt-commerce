import 'dart:async';
import 'package:flutter/material.dart';
import '../services/debug_service.dart';
import '../theme/colors.dart';

/// Pantalla de debugging para visualizar logs, errores y call stack
class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  LogLevel _selectedLevel = LogLevel.debug;
  String _selectedTag = 'TODOS';
  List<DebugLog> _filteredLogs = [];
  bool _autoRefresh = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _filterLogs();

    // Auto-refresh cada 2 segundos si está habilitado
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_autoRefresh && mounted) {
        setState(() {
          _filterLogs();
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _filterLogs() {
    setState(() {
      _filteredLogs = DebugService().logs.where((log) {
        final levelMatch =
            _selectedLevel == LogLevel.debug || log.level == _selectedLevel;
        final tagMatch = _selectedTag == 'TODOS' || log.tag == _selectedTag;
        return levelMatch && tagMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final debugService = DebugService();
    final stats = debugService.getLogStatistics();
    final allTags = debugService.logs.map((log) => log.tag).toSet().toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Console'),
        backgroundColor: UTLVTEColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_autoRefresh ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                _autoRefresh = !_autoRefresh;
              });
            },
            tooltip:
                _autoRefresh ? 'Pausar auto-refresh' : 'Reanudar auto-refresh',
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () {
              _showClearDialog();
            },
            tooltip: 'Limpiar logs',
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _exportLogs(),
            tooltip: 'Exportar logs',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.bug_report), text: 'Logs'),
            Tab(icon: Icon(Icons.error), text: 'Errores'),
            Tab(icon: Icon(Icons.analytics), text: 'Estadísticas'),
            Tab(icon: Icon(Icons.settings), text: 'Configuración'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLogsTab(),
          _buildErrorsTab(),
          _buildStatsTab(stats),
          _buildSettingsTab(allTags),
        ],
      ),
    );
  }

  Widget _buildLogsTab() {
    return Column(
      children: [
        // Filtros
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<LogLevel>(
                  value: _selectedLevel,
                  isExpanded: true,
                  items: LogLevel.values.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(level.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedLevel = value;
                        _filterLogs();
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedTag,
                  isExpanded: true,
                  items: [
                    'TODOS',
                    ...DebugService()
                        .logs
                        .map((log) => log.tag)
                        .toSet()
                        .toList()
                      ..sort()
                  ].map((tag) {
                    return DropdownMenuItem(
                      value: tag,
                      child: Text(tag),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedTag = value;
                        _filterLogs();
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ),

        // Lista de logs
        Expanded(
          child: _filteredLogs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No hay logs para mostrar'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredLogs.length,
                  itemBuilder: (context, index) {
                    final log = _filteredLogs[index];
                    return _buildLogItem(log);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildErrorsTab() {
    final errorLogs = DebugService().getLogsByLevel(LogLevel.error);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.red[50],
          child: Row(
            children: [
              Icon(Icons.error, color: Colors.red[700]),
              const SizedBox(width: 8),
              Text(
                '${errorLogs.length} errores encontrados',
                style: TextStyle(
                  color: Colors.red[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: errorLogs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 64, color: Colors.green),
                      SizedBox(height: 16),
                      Text('¡No hay errores!'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: errorLogs.length,
                  itemBuilder: (context, index) {
                    final log = errorLogs[index];
                    return _buildErrorItem(log);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatsTab(Map<String, int> stats) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas de Logs',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Gráfico de barras simple
          ...stats.entries.map((entry) {
            final total = stats.values.reduce((a, b) => a + b);
            final percentage = total > 0 ? (entry.value / total) * 100 : 0.0;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                            '${entry.value} (${percentage.toStringAsFixed(1)}%)'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: total > 0 ? entry.value / total : 0.0,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getLevelColor(LogLevel.values.firstWhere(
                          (level) => level.name == entry.key,
                          orElse: () => LogLevel.debug,
                        )),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),

          const SizedBox(height: 16),

          // Información adicional
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información del Sistema',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('Total de logs: ${DebugService().logs.length}'),
                  Text(
                      'Último log: ${DebugService().logs.isNotEmpty ? DebugService().logs.last.timestamp : 'N/A'}'),
                  Text('Auto-refresh: ${_autoRefresh ? 'Activo' : 'Inactivo'}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab(List<String> allTags) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configuración de Debug',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Auto-refresh',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SwitchListTile(
                    title: const Text('Actualizar automáticamente'),
                    subtitle:
                        const Text('Los logs se actualizan cada 2 segundos'),
                    value: _autoRefresh,
                    onChanged: (value) {
                      setState(() {
                        _autoRefresh = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Acciones',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.clear_all),
                    title: const Text('Limpiar todos los logs'),
                    onTap: _showClearDialog,
                  ),
                  ListTile(
                    leading: const Icon(Icons.download),
                    title: const Text('Exportar logs'),
                    onTap: _exportLogs,
                  ),
                  ListTile(
                    leading: const Icon(Icons.refresh),
                    title: const Text('Forzar actualización'),
                    onTap: () {
                      setState(() {
                        _filterLogs();
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tags Disponibles',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allTags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        onDeleted: () {
                          // Aquí podrías implementar filtrado por tag
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogItem(DebugLog log) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ExpansionTile(
        leading: Icon(
          _getLevelIcon(log.level),
          color: _getLevelColor(log.level),
        ),
        title: Text(
          log.message,
          style: TextStyle(
            color: _getLevelColor(log.level),
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '[${log.timestamp.toIso8601String()}] ${log.tag}',
          style: TextStyle(
            color: _getLevelColor(log.level).withOpacity(0.7),
          ),
        ),
        children: [
          if (log.error != null) ...[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Error: ${log.error}',
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              ),
            ),
          ],
          if (log.stackTrace != null) ...[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Stack Trace:\n${log.stackTrace}',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorItem(DebugLog log) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: Colors.red[50],
      child: ListTile(
        leading: const Icon(Icons.error, color: Colors.red),
        title: Text(
          log.message,
          style:
              const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '[${log.timestamp.toIso8601String()}] ${log.tag}',
          style: const TextStyle(color: Colors.red),
        ),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Detalles del Error'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mensaje: ${log.message}'),
                    const SizedBox(height: 8),
                    Text('Tag: ${log.tag}'),
                    const SizedBox(height: 8),
                    Text('Timestamp: ${log.timestamp.toIso8601String()}'),
                    if (log.error != null) ...[
                      const SizedBox(height: 8),
                      Text('Error: ${log.error}'),
                    ],
                    if (log.stackTrace != null) ...[
                      const SizedBox(height: 8),
                      Text('Stack Trace:'),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          log.stackTrace.toString(),
                          style: const TextStyle(
                              fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _getLevelIcon(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Icons.bug_report;
      case LogLevel.info:
        return Icons.info;
      case LogLevel.warning:
        return Icons.warning;
      case LogLevel.error:
        return Icons.error;
    }
  }

  Color _getLevelColor(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return Colors.blue;
      case LogLevel.info:
        return Colors.green;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
    }
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpiar Logs'),
        content: const Text(
            '¿Estás seguro de que quieres limpiar todos los logs? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              DebugService().clearLogs();
              Navigator.pop(context);
              setState(() {
                _filterLogs();
              });
            },
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );
  }

  void _exportLogs() {
    final logsText = DebugService().exportLogsAsText();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logs Exportados'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: SingleChildScrollView(
            child: SelectableText(logsText),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
