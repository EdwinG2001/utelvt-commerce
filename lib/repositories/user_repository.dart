import '../models/user.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import '../services/debug_service.dart';

/// Repositorio para gestionar usuarios mediante la API
class UserRepository {
  /// Registrar nuevo usuario
  Future<User> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      DebugService.info('Registrando usuario: $email', tag: 'USER_REPO');
      
      final response = await ApiService.post(
        ApiConfig.register,
        body: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'phone': phone,
        },
      );
      
      // La respuesta debe incluir el usuario y el token
      final userData = response['user'] as Map<String, dynamic>;
      final token = response['token'] as String;
      
      // Guardar token para futuras llamadas
      ApiService.setAuthToken(token);
      
      final user = User.fromJson(userData);
      DebugService.info('Usuario registrado exitosamente', tag: 'USER_REPO');
      
      return user;
    } catch (e) {
      DebugService.error('Error al registrar usuario: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
  
  /// Iniciar sesión
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      DebugService.info('Iniciando sesión: $email', tag: 'USER_REPO');
      
      final response = await ApiService.post(
        ApiConfig.login,
        body: {
          'email': email,
          'password': password,
        },
      );
      
      // La respuesta debe incluir el usuario y el token
      final userData = response['user'] as Map<String, dynamic>;
      final token = response['token'] as String;
      
      // Guardar token para futuras llamadas
      ApiService.setAuthToken(token);
      
      final user = User.fromJson(userData);
      DebugService.info('Inicio de sesión exitoso', tag: 'USER_REPO');
      
      return user;
    } catch (e) {
      DebugService.error('Error al iniciar sesión: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
  
  /// Cerrar sesión
  Future<void> logout() async {
    try {
      DebugService.info('Cerrando sesión', tag: 'USER_REPO');
      
      await ApiService.post(
        ApiConfig.logout,
        requiresAuth: true,
      );
      
      // Limpiar token
      ApiService.clearAuthToken();
      
      DebugService.info('Sesión cerrada exitosamente', tag: 'USER_REPO');
    } catch (e) {
      DebugService.error('Error al cerrar sesión: $e', tag: 'USER_REPO');
      // Limpiar token de todas formas
      ApiService.clearAuthToken();
      rethrow;
    }
  }
  
  /// Obtener perfil del usuario actual
  Future<User> getUserProfile() async {
    try {
      DebugService.info('Obteniendo perfil de usuario', tag: 'USER_REPO');
      
      final response = await ApiService.get(
        ApiConfig.userProfile,
        requiresAuth: true,
      );
      
      final userData = response['user'] as Map<String, dynamic>;
      final user = User.fromJson(userData);
      
      DebugService.info('Perfil obtenido exitosamente', tag: 'USER_REPO');
      return user;
    } catch (e) {
      DebugService.error('Error al obtener perfil: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
  
  /// Actualizar perfil de usuario
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImage,
  }) async {
    try {
      DebugService.info('Actualizando perfil de usuario', tag: 'USER_REPO');
      
      final body = <String, dynamic>{};
      if (firstName != null) body['firstName'] = firstName;
      if (lastName != null) body['lastName'] = lastName;
      if (phone != null) body['phone'] = phone;
      if (profileImage != null) body['profileImage'] = profileImage;
      
      final response = await ApiService.put(
        ApiConfig.updateProfile,
        body: body,
        requiresAuth: true,
      );
      
      final userData = response['user'] as Map<String, dynamic>;
      final user = User.fromJson(userData);
      
      DebugService.info('Perfil actualizado exitosamente', tag: 'USER_REPO');
      return user;
    } catch (e) {
      DebugService.error('Error al actualizar perfil: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
  
  /// Solicitar recuperación de contraseña
  Future<void> forgotPassword(String email) async {
    try {
      DebugService.info('Solicitando recuperación de contraseña', tag: 'USER_REPO');
      
      await ApiService.post(
        ApiConfig.forgotPassword,
        body: {'email': email},
      );
      
      DebugService.info('Solicitud de recuperación enviada', tag: 'USER_REPO');
    } catch (e) {
      DebugService.error('Error al solicitar recuperación: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
  
  /// Resetear contraseña con token
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      DebugService.info('Reseteando contraseña', tag: 'USER_REPO');
      
      await ApiService.post(
        ApiConfig.resetPassword,
        body: {
          'token': token,
          'newPassword': newPassword,
        },
      );
      
      DebugService.info('Contraseña reseteada exitosamente', tag: 'USER_REPO');
    } catch (e) {
      DebugService.error('Error al resetear contraseña: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
  
  /// Subir imagen de perfil
  Future<String> uploadProfileImage(String imagePath) async {
    try {
      DebugService.info('Subiendo imagen de perfil', tag: 'USER_REPO');
      
      final response = await ApiService.uploadImage(
        imagePath,
        fieldName: 'profileImage',
      );
      
      final imageUrl = response['imageUrl'] as String;
      
      DebugService.info('Imagen subida exitosamente', tag: 'USER_REPO');
      return imageUrl;
    } catch (e) {
      DebugService.error('Error al subir imagen: $e', tag: 'USER_REPO');
      rethrow;
    }
  }
}
