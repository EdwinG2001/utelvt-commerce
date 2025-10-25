import 'package:flutter/material.dart';
import '../models/forgot_password_state.dart';

class ForgotPasswordController extends ChangeNotifier {
  ForgotPasswordState _state = const ForgotPasswordState();

  ForgotPasswordState get state => _state;

  void updateEmail(String email) {
    _state = _state.copyWith(email: email, errorMessage: null);
    notifyListeners();
  }

  void updateNewPassword(String password) {
    _state = _state.copyWith(newPassword: password, errorMessage: null);
    notifyListeners();
  }

  void updateConfirmPassword(String password) {
    _state = _state.copyWith(confirmPassword: password, errorMessage: null);
    notifyListeners();
  }

  Future<bool> verifyEmail() async {
    _state = _state.copyWith(isLoading: true, errorMessage: null);
    notifyListeners();

    try {
      // TODO: Implementar la verificación real del correo en la base de datos
      await Future.delayed(const Duration(seconds: 2)); // Simulación

      _state = _state.copyWith(
        isEmailVerified: true,
        isLoading: false,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error al verificar el correo: $e',
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword() async {
    if (_state.newPassword != _state.confirmPassword) {
      _state = _state.copyWith(
        errorMessage: 'Las contraseñas no coinciden',
      );
      notifyListeners();
      return false;
    }

    _state = _state.copyWith(isLoading: true, errorMessage: null);
    notifyListeners();

    try {
      // TODO: Implementar la actualización real de la contraseña en la base de datos
      await Future.delayed(const Duration(seconds: 2)); // Simulación

      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return true;
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error al actualizar la contraseña: $e',
      );
      notifyListeners();
      return false;
    }
  }

  void togglePasswordVisibility() {
    _state = _state.copyWith(isPasswordVisible: !_state.isPasswordVisible);
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _state = _state.copyWith(
        isConfirmPasswordVisible: !_state.isConfirmPasswordVisible);
    notifyListeners();
  }
}
