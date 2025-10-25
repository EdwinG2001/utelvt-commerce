import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'debug_service.dart';

/// Manejador global de errores y excepciones
class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  static bool _isInitialized = false;

  /// Inicializar el manejador de errores
  static void initialize() {
    if (_isInitialized) return;

    _isInitialized = true;

    // Capturar errores de Flutter
    FlutterError.onError = (FlutterErrorDetails details) {
      DebugService.logException(
        details.exception,
        details.stack ?? StackTrace.empty,
        context: 'Flutter Error',
      );

      // En modo debug, mostrar el error en consola
      if (kDebugMode) {
        FlutterError.presentError(details);
      }
    };

    // Capturar errores de zona (async/await)
    PlatformDispatcher.instance.onError = (error, stack) {
      DebugService.logException(
        error,
        stack,
        context: 'Platform Error',
      );
      return true;
    };

    // Capturar errores de zona de manera más específica
    runZonedGuarded(
      () {
        // Tu aplicación se ejecutará aquí
      },
      (error, stack) {
        DebugService.logException(
          error,
          stack,
          context: 'Zone Error',
        );
      },
    );

    DebugService.info('ErrorHandler inicializado correctamente');
  }

  /// Manejar excepción general con opción de mostrar diálogo al usuario
  static void handleException(
    Object error,
    StackTrace stackTrace, {
    String? context,
    Map<String, dynamic>? additionalInfo,
    bool showUserDialog = false,
    BuildContext? buildContext,
  }) {
    logException(
      error,
      stackTrace,
      context: context,
      additionalInfo: additionalInfo,
    );

    // Mostrar diálogo al usuario si se solicitó y hay contexto disponible
    if (showUserDialog && buildContext != null) {
      _showErrorDialog(buildContext, error, context);
    }
  }

  /// Registrar excepción con contexto adicional
  static void logException(
    Object error,
    StackTrace stackTrace, {
    String? context,
    Map<String, dynamic>? additionalInfo,
  }) {
    // Construir contexto completo
    DebugService.logException(
      error,
      stackTrace,
      context: context ?? 'Sin contexto',
    );

    // Log adicional con info extra si se proporciona
    if (additionalInfo != null && kDebugMode) {
      DebugService.debug(
        'Info adicional: ${additionalInfo.toString()}',
        tag: 'ERROR_HANDLER',
      );
    }
  }

  /// Manejar errores de API
  static void handleApiError(
    int statusCode,
    String responseBody, {
    String? endpoint,
    String? method,
  }) {
    final errorMessage = 'API Error: $method $endpoint - Status: $statusCode';
    DebugService.error(
      errorMessage,
      tag: 'API_ERROR',
      error: responseBody,
    );
  }

  /// Manejar errores de red
  static void handleNetworkError(Object error, {String? operation}) {
    DebugService.error(
      operation != null
          ? 'Error de red en $operation: $error'
          : 'Error de red: $error',
      tag: 'NETWORK_ERROR',
      error: error,
    );
  }

  /// Manejar errores de validación
  static void handleValidationError(String field, String message) {
    DebugService.warning(
      'Error de validación en $field: $message',
      tag: 'VALIDATION_ERROR',
    );
  }

  /// Manejar errores de navegación
  static void handleNavigationError(Object error, String route) {
    DebugService.error(
      'Error de navegación a $route: $error',
      tag: 'NAVIGATION_ERROR',
      error: error,
    );
  }

  /// Mostrar diálogo de error al usuario
  static void _showErrorDialog(
    BuildContext context,
    Object error,
    String? contextInfo,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ha ocurrido un error inesperado.'),
            if (contextInfo != null) ...[
              const SizedBox(height: 8),
              Text('Contexto: $contextInfo'),
            ],
            const SizedBox(height: 8),
            Text('Error: $error'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showDebugInfo(context, error);
            },
            child: const Text('Ver Detalles'),
          ),
        ],
      ),
    );
  }

  /// Mostrar información de debug
  static void _showDebugInfo(BuildContext context, Object error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información de Debug'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Error: $error'),
              const SizedBox(height: 16),
              Text('Logs recientes:'),
              const SizedBox(height: 8),
              ...DebugService().logs.take(5).map((log) => Text(
                    '${log.timestamp}: ${log.level.name} - ${log.message}',
                    style:
                        const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  )),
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
  }

  /// Wrapper para funciones que pueden fallar
  static Future<T?> safeCall<T>(
    Future<T> Function() operation, {
    String? context,
    T? defaultValue,
    bool showUserDialog = false,
    BuildContext? buildContext,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      handleException(
        error,
        stackTrace,
        context: context,
        showUserDialog: showUserDialog,
        buildContext: buildContext,
      );
      return defaultValue;
    }
  }

  /// Wrapper para funciones síncronas que pueden fallar
  static T? safeCallSync<T>(
    T Function() operation, {
    String? context,
    T? defaultValue,
    bool showUserDialog = false,
    BuildContext? buildContext,
  }) {
    try {
      return operation();
    } catch (error, stackTrace) {
      handleException(
        error,
        stackTrace,
        context: context,
        showUserDialog: showUserDialog,
        buildContext: buildContext,
      );
      return defaultValue;
    }
  }
}

/// Mixin para widgets que necesitan manejo de errores
mixin ErrorHandlerMixin<T extends StatefulWidget> on State<T> {
  /// Manejar error con contexto del widget
  void handleError(Object error, StackTrace stackTrace, {String? operation}) {
    ErrorHandler.handleException(
      error,
      stackTrace,
      context: '${T.toString()}${operation != null ? ' - $operation' : ''}',
      showUserDialog: true,
      buildContext: context,
    );
  }

  /// Wrapper seguro para operaciones async
  Future<R?> safeAsync<R>(
    Future<R> Function() operation, {
    String? operationName,
    R? defaultValue,
  }) async {
    return ErrorHandler.safeCall(
      operation,
      context:
          '${T.toString()}${operationName != null ? ' - $operationName' : ''}',
      defaultValue: defaultValue,
      showUserDialog: true,
      buildContext: context,
    );
  }

  /// Wrapper seguro para operaciones síncronas
  R? safeSync<R>(
    R Function() operation, {
    String? operationName,
    R? defaultValue,
  }) {
    return ErrorHandler.safeCallSync(
      operation,
      context:
          '${T.toString()}${operationName != null ? ' - $operationName' : ''}',
      defaultValue: defaultValue,
      showUserDialog: true,
      buildContext: context,
    );
  }
}
