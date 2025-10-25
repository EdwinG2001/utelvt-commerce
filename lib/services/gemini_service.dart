import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'debug_service.dart';

class ProductAnalysis {
  final String name;
  final String color;
  final String condition;
  final String description;

  ProductAnalysis({
    required this.name,
    required this.color,
    required this.condition,
    required this.description,
  });

  factory ProductAnalysis.fromResponse(String response) {
    // Parsear la respuesta formateada de Gemini
    final lines = response.split('\n');
    String name = '', color = '', condition = '', description = '';

    for (var line in lines) {
      if (line.startsWith('Nombre del objeto:')) {
        name = line.split(':')[1].trim();
      } else if (line.startsWith('Color:')) {
        color = line.split(':')[1].trim();
      } else if (line.startsWith('Estado visual:')) {
        condition = line.split(':')[1].trim();
      } else if (line.startsWith('Descripción:')) {
        description = line.split(':')[1].trim();
      }
    }

    return ProductAnalysis(
      name: name,
      color: color,
      condition: condition,
      description: description,
    );
  }
}

class GeminiService {
  static const String apiKey = 'AIzaSyDNQxyoSupGS2gsO-ox0_60o9ALUMV6q0E';
  // Use the model endpoint that matches the Java example (gemini-2.5-flash)
  static const String baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static Future<ProductAnalysis> analyzeProductImage(File imageFile) async {
    try {
      // Validar tamaño del archivo (máximo 20MB)
      final fileSize = await imageFile.length();
      if (fileSize > 20 * 1024 * 1024) {
        throw Exception('La imagen es demasiado grande (máximo 20MB)');
      }

      // Leer y codificar la imagen
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Detectar tipo MIME
      final mimeType = _getMimeType(imageFile.path);

      // Construir el prompt
      final prompt = '''
Analiza esta imagen de un objeto para venta y responde SOLO con este formato exacto, sin texto adicional:
Nombre del objeto: [Nombre preciso y comercial del objeto, como 'Jordan 4 Thunder' o 'Toyota GR Supra']
Color: [Colores principales, como 'Blanco con negro y detalles amarillos']
Estado visual: [Condición aparente, como 'Como nuevo', 'Usado con desgaste mínimo' o 'En mal estado']
Descripción: [Descripción corta de 2-3 líneas máximo, destacando características clave, historia breve si aplica, y por qué es atractivo para comprar. Sé conciso y atractivo para ventas.]

Si no es un objeto vendible o la imagen no es clara, indica 'No detectable' en los campos.''';

      // Construir el cuerpo de la solicitud
      final requestBody = {
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {
                'inline_data': {'mime_type': mimeType, 'data': base64Image}
              }
            ]
          }
        ]
      };

      // Realizar la solicitud HTTP
      final uri = Uri.parse('$baseUrl?key=$apiKey');
      // Debug: print minimal request info
      // Avoid printing full base64 image to logs; print size instead
      final contents = requestBody['contents'] as List<dynamic>?;
      int imageSize = 0;
      if (contents != null && contents.isNotEmpty) {
        final parts = contents[0]['parts'] as List<dynamic>?;
        if (parts != null && parts.length > 1) {
          final inlineData = parts[1]['inline_data'] as Map<String, dynamic>?;
          if (inlineData != null && inlineData['data'] is String) {
            imageSize = (inlineData['data'] as String).length;
          }
        }
      }
      DebugService.debug(
          'Gemini request -> uri: $uri, prompt length: ${prompt.length}, image (base64) length: $imageSize',
          tag: 'GEMINI');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        // Include body to help diagnose 404 / permission errors
        DebugService.error(
            'Error en la API de Gemini: ${response.statusCode} - ${response.body}',
            tag: 'GEMINI');
        throw Exception(
            'Error en la API de Gemini: ${response.statusCode} - ${response.body}');
      }

      // Parsear la respuesta
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['error'] != null) {
        DebugService.error(
            'Error de Gemini: ${jsonResponse['error']['message']}',
            tag: 'GEMINI');
        throw Exception('Error de Gemini: ${jsonResponse['error']['message']}');
      }

      // Guardar el texto de la respuesta (candidates may vary)
      final candidates = jsonResponse['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        DebugService.error(
            'Respuesta de Gemini sin candidatos: ${response.body}',
            tag: 'GEMINI');
        throw Exception('Respuesta de Gemini sin candidatos: ${response.body}');
      }
      final text = (candidates[0]['content']['parts'] as List<dynamic>)[0]
          ['text'] as String;

      DebugService.info('Análisis de imagen completado exitosamente',
          tag: 'GEMINI');
      return ProductAnalysis.fromResponse(text);
    } catch (e, stackTrace) {
      DebugService.logException(e, stackTrace,
          context: 'GeminiService.analyzeProductImage');
      throw Exception('Error al analizar la imagen: $e');
    }
  }

  static String _getMimeType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
