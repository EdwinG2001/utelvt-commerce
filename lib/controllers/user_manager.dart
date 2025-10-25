import 'package:flutter/material.dart';
import '../models/user.dart';

class UserManager extends ChangeNotifier {
  Map<String, User> _users = {};
  String? _currentUserId;
  User? _currentUser;

  User? get currentUser => _currentUser;
  String? get currentUserId => _currentUserId;
  bool get isLoggedIn => _currentUser != null;

  // Crear o obtener usuario
  User createOrGetUser({
    required String email,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    // Si el usuario ya existe, devolverlo
    if (_users.containsKey(email)) {
      return _users[email]!;
    }

    // Crear nuevo usuario
    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      firstName: firstName ?? 'Usuario',
      lastName: lastName ?? 'UTLVTE',
      email: email,
      phone: phone ?? '0959512345',
      createdAt: DateTime.now(),
      isVerified: true,
    );

    _users[email] = user;
    notifyListeners();
    return user;
  }

  // Iniciar sesión con un usuario específico
  void loginUser(String email) {
    if (_users.containsKey(email)) {
      _currentUserId = email;
      _currentUser = _users[email];
      notifyListeners();
    }
  }

  // Cerrar sesión
  void logout() {
    _currentUserId = null;
    _currentUser = null;
    notifyListeners();
  }

  // Actualizar perfil del usuario actual
  void updateCurrentUserProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImage,
  }) {
    if (_currentUser != null && _currentUserId != null) {
      _currentUser = _currentUser!.copyWith(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        profileImage: profileImage,
      );
      _users[_currentUserId!] = _currentUser!;
      notifyListeners();
    }
  }

  // Obtener usuario por email
  User? getUserByEmail(String email) {
    return _users[email];
  }

  // Verificar si un email ya está registrado
  bool isEmailRegistered(String email) {
    return _users.containsKey(email);
  }

  // Obtener todos los usuarios (para debugging)
  Map<String, User> get allUsers => Map.from(_users);
}


