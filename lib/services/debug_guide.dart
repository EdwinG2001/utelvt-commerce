/// Guía de uso del sistema de debugging de UTLVTE Commerce
///
/// Este archivo contiene ejemplos y documentación sobre cómo usar
/// el sistema de debugging integrado en la aplicación.

import 'debug_service.dart';
import 'error_handler.dart';

/// Ejemplos de uso del sistema de debugging
class DebugGuide {
  /// Ejemplo 1: Logging básico
  static void ejemploLoggingBasico() {
    // Log de información
    DebugService.info('Usuario inició sesión', tag: 'AUTH');

    // Log de advertencia
    DebugService.warning('Conexión lenta detectada', tag: 'NETWORK');

    // Log de error
    DebugService.error('Error al cargar datos', tag: 'DATA');

    // Log de debug
    DebugService.debug('Variable x = 42', tag: 'CALC');
  }

  /// Ejemplo 2: Logging con contexto y stack trace
  static void ejemploLoggingConContexto() {
    try {
      // Simular una operación que puede fallar
      throw Exception('Error simulado');
    } catch (error, stackTrace) {
      // Log de excepción con contexto
      DebugService.logException(
        error,
        stackTrace,
        context: 'Procesamiento de datos',
      );
    }
  }

  /// Ejemplo 3: Logging de navegación
  static void ejemploLoggingNavegacion() {
    // Log cuando el usuario navega a una pantalla
    DebugService.navigation('/profile', parameters: {'userId': '123'});

    // Log de navegación simple
    DebugService.navigation('/home');
  }

  /// Ejemplo 4: Logging de API
  static void ejemploLoggingAPI() {
    // Log de llamada exitosa
    DebugService.apiCall(
      '/api/products',
      method: 'GET',
      statusCode: 200,
      response: '{"products": []}',
    );

    // Log de error de API
    DebugService.apiCall(
      '/api/login',
      method: 'POST',
      statusCode: 401,
    );
  }

  /// Ejemplo 5: Logging de performance
  static void ejemploLoggingPerformance() {
    final stopwatch = Stopwatch()..start();

    // Simular operación costosa
    Future.delayed(const Duration(milliseconds: 500), () {
      stopwatch.stop();
      DebugService.performance('Carga de productos', stopwatch.elapsed);
    });
  }

  /// Ejemplo 6: Uso del ErrorHandler
  static void ejemploErrorHandler() {
    // Manejo seguro de operaciones async
    ErrorHandler.safeCall(
      () async {
        // Operación que puede fallar
        await Future.delayed(const Duration(seconds: 1));
        throw Exception('Error simulado');
      },
      context: 'Carga de datos',
      defaultValue: 'Valor por defecto',
    );

    // Manejo seguro de operaciones síncronas
    ErrorHandler.safeCallSync(
      () {
        // Operación síncrona que puede fallar
        return 'Resultado exitoso';
      },
      context: 'Validación de datos',
      defaultValue: 'Error',
    );
  }

  /// Ejemplo 7: Uso del mixin ErrorHandlerMixin
  static void ejemploMixinEnWidget() {
    // En un StatefulWidget, puedes usar el mixin:
    /*
    class MiWidget extends StatefulWidget with ErrorHandlerMixin {
      @override
      Widget build(BuildContext context) {
        return ElevatedButton(
          onPressed: () {
            // Operación segura con manejo automático de errores
            safeAsync(
              () async {
                await Future.delayed(const Duration(seconds: 1));
                throw Exception('Error simulado');
              },
              operationName: 'Carga de datos',
              defaultValue: null,
            );
          },
          child: Text('Probar'),
        );
      }
    }
    */
  }

  /// Ejemplo 8: Configuración de logging en controladores
  static void ejemploEnControladores() {
    // En un controlador, puedes agregar logging:
    /*
    class MiController extends ChangeNotifier {
      void realizarOperacion() {
        DebugService.info('Iniciando operación', tag: 'CONTROLLER');
        
        try {
          // Lógica del controlador
          DebugService.info('Operación completada', tag: 'CONTROLLER');
        } catch (error, stackTrace) {
          ErrorHandler.handleException(
            error,
            stackTrace,
            context: 'MiController.realizarOperacion',
          );
        }
      }
    }
    */
  }

  /// Ejemplo 9: Filtrado y búsqueda de logs
  static void ejemploFiltradoLogs() {
    final debugService = DebugService();

    // Obtener logs por nivel (para análisis)
    debugService.getLogsByLevel(LogLevel.error);

    // Obtener logs por tag (para análisis)
    debugService.getLogsByTag('AUTH');

    // Obtener estadísticas
    final stats = debugService.getLogStatistics();
    print('Estadísticas: $stats');

    // Exportar logs
    final logsText = debugService.exportLogsAsText();
    print('Logs exportados: $logsText');
  }

  /// Ejemplo 10: Configuración de debugging en main.dart
  static void ejemploConfiguracionMain() {
    /*
    void main() {
      // Inicializar el manejador de errores
      ErrorHandler.initialize();
      
      // Log de inicio de la aplicación
      DebugService.info('Aplicación iniciada');
      
      runApp(const MiApp());
    }
    */
  }
}

/// Niveles de logging disponibles
/// 
/// - DEBUG: Información detallada para debugging
/// - INFO: Información general sobre el funcionamiento
/// - WARNING: Advertencias que no impiden el funcionamiento
/// - ERROR: Errores que afectan el funcionamiento

/// Tags recomendados para diferentes módulos
/// 
/// - AUTH: Autenticación y autorización
/// - NAVIGATION: Navegación entre pantallas
/// - API: Llamadas a APIs externas
/// - DATABASE: Operaciones de base de datos
/// - UI: Interacciones de usuario
/// - NETWORK: Operaciones de red
/// - PERFORMANCE: Métricas de rendimiento
/// - VALIDATION: Validación de datos
/// - GEMINI: Servicio de análisis de imágenes
/// - CART: Operaciones del carrito
/// - PRODUCTS: Gestión de productos
/// - ORDERS: Gestión de pedidos

/// Cómo acceder a la pantalla de debug
/// 
/// 1. En modo debug, abre el drawer de la aplicación
/// 2. Busca la opción "Debug Console"
/// 3. Navega por las diferentes pestañas:
///    - Logs: Ver todos los logs con filtros
///    - Errores: Ver solo los errores
///    - Estadísticas: Ver métricas de logs
///    - Configuración: Ajustar opciones de debug
/// 
/// Funciones disponibles en la pantalla de debug:
/// - Filtrar por nivel de log (DEBUG, INFO, WARNING, ERROR)
/// - Filtrar por tag
/// - Auto-refresh de logs en tiempo real
/// - Exportar logs a texto
/// - Limpiar todos los logs
/// - Ver detalles completos de errores con stack trace

