import 'package:flutter/material.dart';
import '../models/user.dart';

class UserController extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  UserController() {
    // Crear usuario por defecto al inicializar
    createDefaultUser();
  }

  // Simular usuario registrado (en una app real vendría de la base de datos)
  void setCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  // Simular login con datos del usuario
  void loginUser(String email, String password) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simular llamada de red
    Future.delayed(const Duration(milliseconds: 500), () {
      // Crear usuario simulado basado en el email
      final emailParts = email.split('@')[0].split('.');
      final firstName = emailParts.isNotEmpty ? emailParts[0] : 'Usuario';
      final lastName = emailParts.length > 1 ? emailParts[1] : 'UTLVTE';
      
      final user = User(
        id: '1',
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: '0959512345',
        createdAt: DateTime.now(),
        isVerified: true,
      );
      
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
    });
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImage,
  }) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        profileImage: profileImage,
      );
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Crear usuario por defecto para testing
  void createDefaultUser() {
    final user = User(
      id: '1',
      firstName: 'Usuario',
      lastName: 'UTLVTE',
      email: 'usuario@utlvte.edu.ec',
      phone: '0959512345',
      createdAt: DateTime.now(),
      isVerified: true,
    );
    
    _currentUser = user;
    notifyListeners();
  }
}
