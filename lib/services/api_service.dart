import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'debug_service.dart';
import 'error_handler.dart';

/// Servicio base para todas las llamadas HTTP a la API
class ApiService {
  static String? _authToken;
  
  /// Establecer token de autenticación
  static void setAuthToken(String token) {
    _authToken = token;
    DebugService.info('Token de autenticación establecido', tag: 'API');
  }
  
  /// Limpiar token de autenticación
  static void clearAuthToken() {
    _authToken = null;
    DebugService.info('Token de autenticación eliminado', tag: 'API');
  }
  
  /// GET request
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    bool requiresAuth = false,
  }) async {
    try {
      final url = _buildUrl(endpoint, queryParameters);
      final headers = requiresAuth ? _getAuthHeaders() : ApiConfig.defaultHeaders;
      
      DebugService.apiCall(endpoint, method: 'GET');
      
      final response = await http
          .get(url, headers: headers)
          .timeout(ApiConfig.connectionTimeout);
      
      return _handleResponse(response, endpoint);
    } catch (e, stackTrace) {
      return _handleError(e, stackTrace, 'GET $endpoint');
    }
  }
  
  /// POST request
  static Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
  }) async {
    try {
      final url = _buildUrl(endpoint);
      final headers = requiresAuth ? _getAuthHeaders() : ApiConfig.defaultHeaders;
      
      DebugService.apiCall(endpoint, method: 'POST');
      
      final response = await http
          .post(
            url,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.connectionTimeout);
      
      return _handleResponse(response, endpoint);
    } catch (e, stackTrace) {
      return _handleError(e, stackTrace, 'POST $endpoint');
    }
  }
  
  /// PUT request
  static Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final url = _buildUrl(endpoint);
      final headers = requiresAuth ? _getAuthHeaders() : ApiConfig.defaultHeaders;
      
      DebugService.apiCall(endpoint, method: 'PUT');
      
      final response = await http
          .put(
            url,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.connectionTimeout);
      
      return _handleResponse(response, endpoint);
    } catch (e, stackTrace) {
      return _handleError(e, stackTrace, 'PUT $endpoint');
    }
  }
  
  /// DELETE request
  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool requiresAuth = true,
  }) async {
    try {
      final url = _buildUrl(endpoint);
      final headers = requiresAuth ? _getAuthHeaders() : ApiConfig.defaultHeaders;
      
      DebugService.apiCall(endpoint, method: 'DELETE');
      
      final response = await http
          .delete(url, headers: headers)
          .timeout(ApiConfig.connectionTimeout);
      
      return _handleResponse(response, endpoint);
    } catch (e, stackTrace) {
      return _handleError(e, stackTrace, 'DELETE $endpoint');
    }
  }
  
  /// Upload image with multipart/form-data
  static Future<Map<String, dynamic>> uploadImage(
    String filePath, {
    required String fieldName,
    Map<String, String>? additionalFields,
  }) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.uploadImage}');
      final request = http.MultipartRequest('POST', url);
      
      // Add auth header
      if (_authToken != null) {
        request.headers['Authorization'] = 'Bearer $_authToken';
      }
      
      // Add image file
      final file = await http.MultipartFile.fromPath(fieldName, filePath);
      request.files.add(file);
      
      // Add additional fields
      if (additionalFields != null) {
        request.fields.addAll(additionalFields);
      }
      
      DebugService.apiCall(ApiConfig.uploadImage, method: 'POST (Multipart)');
      
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60), // Mayor timeout para uploads
      );
      
      final response = await http.Response.fromStream(streamedResponse);
      
      return _handleResponse(response, ApiConfig.uploadImage);
    } catch (e, stackTrace) {
      return _handleError(e, stackTrace, 'UPLOAD ${ApiConfig.uploadImage}');
    }
  }
  
  // ==================== MÉTODOS PRIVADOS ====================
  
  /// Construir URL con query parameters
  static Uri _buildUrl(String endpoint, [Map<String, String>? queryParameters]) {
    final url = '${ApiConfig.baseUrl}$endpoint';
    return queryParameters != null
        ? Uri.parse(url).replace(queryParameters: queryParameters)
        : Uri.parse(url);
  }
  
  /// Obtener headers con autenticación
  static Map<String, String> _getAuthHeaders() {
    if (_authToken == null) {
      throw Exception('Token de autenticación no disponible');
    }
    return ApiConfig.getAuthHeaders(_authToken!);
  }
  
  /// Manejar respuesta HTTP
  static Map<String, dynamic> _handleResponse(
    http.Response response,
    String endpoint,
  ) {
    DebugService.apiCall(
      endpoint,
      statusCode: response.statusCode,
      response: response.body,
    );
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Respuesta exitosa
      if (response.body.isEmpty) {
        return {'success': true};
      }
      return json.decode(response.body) as Map<String, dynamic>;
    } else if (response.statusCode == 401) {
      // No autorizado - token inválido
      clearAuthToken();
      throw ApiException(
        'Sesión expirada. Por favor inicia sesión nuevamente.',
        response.statusCode,
      );
    } else if (response.statusCode == 404) {
      throw ApiException('Recurso no encontrado', response.statusCode);
    } else if (response.statusCode >= 500) {
      throw ApiException(
        'Error del servidor. Intenta nuevamente más tarde.',
        response.statusCode,
      );
    } else {
      // Otros errores
      final errorData = json.decode(response.body);
      final message = errorData['message'] ?? errorData['error'] ?? 'Error desconocido';
      throw ApiException(message, response.statusCode);
    }
  }
  
  /// Manejar errores de conexión
  static Map<String, dynamic> _handleError(
    Object error,
    StackTrace stackTrace,
    String context,
  ) {
    DebugService.error('Error en API: $error', tag: 'API');
    ErrorHandler.handleException(error, stackTrace, context: context);
    
    if (error is SocketException) {
      throw ApiException(
        'Sin conexión a internet. Verifica tu conexión.',
        0,
      );
    } else if (error is http.ClientException) {
      throw ApiException(
        'Error de conexión con el servidor.',
        0,
      );
    } else if (error is ApiException) {
      throw error;
    } else {
      throw ApiException('Error inesperado: ${error.toString()}', 0);
    }
  }
}

/// Excepción personalizada para errores de API
class ApiException implements Exception {
  final String message;
  final int statusCode;
  
  ApiException(this.message, this.statusCode);
  
  @override
  String toString() => 'ApiException($statusCode): $message';
}
