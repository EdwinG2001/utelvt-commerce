import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Servicio centralizado para debugging y logging
class DebugService {
  static final DebugService _instance = DebugService._internal();
  factory DebugService() => _instance;
  DebugService._internal();

  static const String _debugTag = 'UTLVTE_DEBUG';
  static const String _errorTag = 'UTLVTE_ERROR';
  static const String _warningTag = 'UTLVTE_WARNING';
  static const String _infoTag = 'UTLVTE_INFO';

  // Lista para almacenar logs en memoria
  final List<DebugLog> _logs = [];
  final int _maxLogs = 1000; // Máximo de logs en memoria

  List<DebugLog> get logs => List.unmodifiable(_logs);

  /// Log de información general
  static void info(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _instance._addLog(
      DebugLog(
        level: LogLevel.info,
        message: message,
        tag: tag ?? _infoTag,
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
      ),
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: tag ?? _infoTag,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Log de advertencias
  static void warning(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _instance._addLog(
      DebugLog(
        level: LogLevel.warning,
        message: message,
        tag: tag ?? _warningTag,
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
      ),
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: tag ?? _warningTag,
        level: 900, // Warning level
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Log de errores
  static void error(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _instance._addLog(
      DebugLog(
        level: LogLevel.error,
        message: message,
        tag: tag ?? _errorTag,
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
      ),
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: tag ?? _errorTag,
        level: 1000, // Error level
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Log de debug
  static void debug(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    _instance._addLog(
      DebugLog(
        level: LogLevel.debug,
        message: message,
        tag: tag ?? _debugTag,
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
      ),
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: tag ?? _debugTag,
        level: 500, // Debug level
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Log de excepciones con call stack completo
  static void logException(Object exception, StackTrace stackTrace,
      {String? context}) {
    final message = context != null
        ? 'Excepción en $context: $exception'
        : 'Excepción: $exception';

    _instance._addLog(
      DebugLog(
        level: LogLevel.error,
        message: message,
        tag: _errorTag,
        timestamp: DateTime.now(),
        error: exception,
        stackTrace: stackTrace,
      ),
    );

    if (kDebugMode) {
      developer.log(
        message,
        name: _errorTag,
        level: 1000,
        error: exception,
        stackTrace: stackTrace,
      );
    }
  }

  /// Log de navegación
  static void navigation(String route, {Map<String, dynamic>? parameters}) {
    final message = parameters != null
        ? 'Navegando a $route con parámetros: $parameters'
        : 'Navegando a $route';

    info(message, tag: 'NAVIGATION');
  }

  /// Log de API calls
  static void apiCall(String endpoint,
      {String? method, int? statusCode, String? response}) {
    final message = 'API $method $endpoint - Status: $statusCode';
    info(message, tag: 'API');

    if (response != null && kDebugMode) {
      debug('Respuesta API: $response', tag: 'API');
    }
  }

  /// Log de performance
  static void performance(String operation, Duration duration) {
    final message = '$operation tomó ${duration.inMilliseconds}ms';
    info(message, tag: 'PERFORMANCE');
  }

  /// Agregar log a la lista interna
  void _addLog(DebugLog log) {
    _logs.add(log);

    // Mantener solo los últimos logs
    if (_logs.length > _maxLogs) {
      _logs.removeAt(0);
    }
  }

  /// Limpiar logs
  void clearLogs() {
    _logs.clear();
  }

  /// Obtener logs por nivel
  List<DebugLog> getLogsByLevel(LogLevel level) {
    return _logs.where((log) => log.level == level).toList();
  }

  /// Obtener logs por tag
  List<DebugLog> getLogsByTag(String tag) {
    return _logs.where((log) => log.tag == tag).toList();
  }

  /// Exportar logs a texto
  String exportLogsAsText() {
    final buffer = StringBuffer();
    buffer.writeln('=== LOGS DE DEBUG UTLVTE COMMERCE ===');
    buffer.writeln('Generado: ${DateTime.now()}');
    buffer.writeln('Total de logs: ${_logs.length}');
    buffer.writeln('');

    for (final log in _logs) {
      buffer.writeln(
          '[${log.timestamp}] ${log.level.name.toUpperCase()} [${log.tag}]');
      buffer.writeln('Mensaje: ${log.message}');

      if (log.error != null) {
        buffer.writeln('Error: ${log.error}');
      }

      if (log.stackTrace != null) {
        buffer.writeln('Stack Trace:');
        buffer.writeln(log.stackTrace.toString());
      }

      buffer.writeln('---');
    }

    return buffer.toString();
  }

  /// Obtener estadísticas de logs
  Map<String, int> getLogStatistics() {
    final stats = <String, int>{};

    for (final level in LogLevel.values) {
      stats[level.name] = _logs.where((log) => log.level == level).length;
    }

    return stats;
  }
}

/// Niveles de log
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Modelo para representar un log
class DebugLog {
  final LogLevel level;
  final String message;
  final String tag;
  final DateTime timestamp;
  final Object? error;
  final StackTrace? stackTrace;

  DebugLog({
    required this.level,
    required this.message,
    required this.tag,
    required this.timestamp,
    this.error,
    this.stackTrace,
  });

  @override
  String toString() {
    return '[${timestamp.toIso8601String()}] ${level.name.toUpperCase()} [${tag}] $message';
  }
}

/// Widget para mostrar logs en tiempo real
class DebugLogViewer extends StatefulWidget {
  const DebugLogViewer({super.key});

  @override
  State<DebugLogViewer> createState() => _DebugLogViewerState();
}

class _DebugLogViewerState extends State<DebugLogViewer> {
  LogLevel _selectedLevel = LogLevel.debug;
  String _selectedTag = 'TODOS';
  List<DebugLog> _filteredLogs = [];

  @override
  void initState() {
    super.initState();
    _filterLogs();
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
        title: const Text('Debug Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () {
              debugService.clearLogs();
              _filterLogs();
            },
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _exportLogs(),
          ),
        ],
      ),
      body: Column(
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
                    items: ['TODOS', ...allTags].map((tag) {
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

          // Estadísticas
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: stats.entries.map((entry) {
                return Column(
                  children: [
                    Text(
                      entry.value.toString(),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(entry.key.toUpperCase()),
                  ],
                );
              }).toList(),
            ),
          ),

          // Lista de logs
          Expanded(
            child: ListView.builder(
              itemCount: _filteredLogs.length,
              itemBuilder: (context, index) {
                final log = _filteredLogs[index];
                return _buildLogItem(log);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogItem(DebugLog log) {
    Color? backgroundColor;
    Color? textColor;

    switch (log.level) {
      case LogLevel.debug:
        backgroundColor = Colors.blue[50];
        textColor = Colors.blue[800];
        break;
      case LogLevel.info:
        backgroundColor = Colors.green[50];
        textColor = Colors.green[800];
        break;
      case LogLevel.warning:
        backgroundColor = Colors.orange[50];
        textColor = Colors.orange[800];
        break;
      case LogLevel.error:
        backgroundColor = Colors.red[50];
        textColor = Colors.red[800];
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: backgroundColor,
      child: ExpansionTile(
        title: Text(
          log.message,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '[${log.timestamp.toIso8601String()}] ${log.tag}',
          style: TextStyle(color: textColor?.withOpacity(0.7)),
        ),
        children: [
          if (log.error != null) ...[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Error: ${log.error}',
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
          ],
          if (log.stackTrace != null) ...[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Stack Trace:\n${log.stackTrace}',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _exportLogs() {
    final logsText = DebugService().exportLogsAsText();
    // Aquí podrías implementar la funcionalidad de exportar
    // Por ejemplo, mostrar un diálogo con el texto o guardarlo en un archivo
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logs Exportados'),
        content: SingleChildScrollView(
          child: SelectableText(logsText),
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
