import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/login_state.dart';
import 'navigation_controller.dart';
import 'user_controller.dart';
import 'user_manager.dart';
import 'user_data_manager.dart';
import '../services/debug_service.dart';
import '../services/error_handler.dart';

class LoginController extends ChangeNotifier {
  LoginState _state = const LoginState();
  final NavigationController _navigationController;
  UserController? _userController;

  LoginController(this._navigationController);

  void setUserController(UserController userController) {
    _userController = userController;
  }

  LoginState get state => _state;

  void updateEmail(String email) {
    _state = _state.copyWith(email: email, errorMessage: null);
    notifyListeners();
  }

  void updatePassword(String password) {
    _state = _state.copyWith(password: password, errorMessage: null);
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _state = _state.copyWith(isPasswordVisible: !_state.isPasswordVisible);
    notifyListeners();
  }

  void login(BuildContext context) {
    if (_validateForm()) {
      _state = _state.copyWith(isLoading: true, errorMessage: null);
      notifyListeners();

      DebugService.info('Iniciando proceso de login', tag: 'LOGIN');

      // Simular llamada de red
      Future.delayed(const Duration(seconds: 2), () {
        try {
          _state = _state.copyWith(isLoading: false);
          notifyListeners();

          // Usar el nuevo sistema de usuarios
          final userManager = context.read<UserManager>();
          final userDataManager = context.read<UserDataManager>();

          // Crear o obtener usuario
          final user = userManager.createOrGetUser(email: _state.email);

          // Configurar usuario actual
          userManager.loginUser(_state.email);
          userDataManager.setCurrentUser(_state.email);

          // Actualizar UserController para compatibilidad
          if (_userController != null) {
            _userController!.setCurrentUser(user);
          }

          _navigationController.login();

          DebugService.info('Login exitoso para ${_state.email}', tag: 'LOGIN');
        } catch (error, stackTrace) {
          ErrorHandler.handleException(
            error,
            stackTrace,
            context: 'Login Controller',
            showUserDialog: true,
            buildContext: context,
          );

          _state = _state.copyWith(
            isLoading: false,
            errorMessage: 'Error durante el login: $error',
          );
          notifyListeners();
        }
      });
    }
  }

  bool _validateForm() {
    final email = _state.email.trim();
    final password = _state.password.trim();

    if (email.isEmpty) {
      _state = _state.copyWith(errorMessage: 'El correo es requerido');
      notifyListeners();
      return false;
    }

    // Verificar que el correo pertenezca al dominio institucional primero.
    // Esto mostrará la advertencia incluso si el campo no contiene un '@' (por ejemplo: "asd").
    final emailLower = email.toLowerCase();
    if (!emailLower.endsWith('@utelvt.edu.ec')) {
      _state = _state.copyWith(
        errorMessage:
            'Por favor verifica que el correo sea parte de la institución (@utelvt.edu.ec)',
      );
      notifyListeners();
      return false;
    }

    // Si ya tiene el dominio correcto, validar formato general del email.
    if (!_isValidEmail(email)) {
      _state = _state.copyWith(errorMessage: 'Ingresa un correo válido');
      notifyListeners();
      return false;
    }

    if (password.isEmpty) {
      _state = _state.copyWith(errorMessage: 'La contraseña es requerida');
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _state = _state.copyWith(
          errorMessage: 'La contraseña debe tener al menos 6 caracteres');
      notifyListeners();
      return false;
    }

    return true;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
