import 'package:flutter/material.dart';
import '../models/register_state.dart';

class RegisterController extends ChangeNotifier {
  RegisterState _state = const RegisterState();

  RegisterState get state => _state;

  void updateFirstName(String firstName) {
    _state = _state.copyWith(firstName: firstName, errorMessage: null);
    notifyListeners();
  }

  void updateLastName(String lastName) {
    _state = _state.copyWith(lastName: lastName, errorMessage: null);
    notifyListeners();
  }

  void updateEmail(String email) {
    _state = _state.copyWith(email: email, errorMessage: null);
    notifyListeners();
  }

  void updatePhone(String phone) {
    _state = _state.copyWith(phone: phone, errorMessage: null);
    notifyListeners();
  }

  void updatePassword(String password) {
    _state = _state.copyWith(password: password, errorMessage: null);
    notifyListeners();
  }

  void updateConfirmPassword(String confirmPassword) {
    _state =
        _state.copyWith(confirmPassword: confirmPassword, errorMessage: null);
    notifyListeners();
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

  void register() {
    if (_validateForm()) {
      _state = _state.copyWith(isLoading: true, errorMessage: null);
      notifyListeners();

      // Simular llamada de red
      Future.delayed(const Duration(seconds: 2), () {
        _state = _state.copyWith(isLoading: false);
        notifyListeners();

        // Mostrar mensaje de éxito y redirigir automáticamente
        _showSuccessMessage();
      });
    }
  }

  void _showSuccessMessage() {
    // Mostrar mensaje de éxito sin redirigir automáticamente
    _state = _state.copyWith(
      errorMessage: null,
      successMessage:
          '¡Registro exitoso! Ahora puedes regresar a la pantalla de Login para iniciar sesión.',
    );
    notifyListeners();
  }

  bool _validateForm() {
    final firstName = _state.firstName.trim();
    final lastName = _state.lastName.trim();
    final email = _state.email.trim();
    final phone = _state.phone.trim();
    final password = _state.password.trim();
    final confirmPassword = _state.confirmPassword.trim();

    if (firstName.isEmpty) {
      _state = _state.copyWith(errorMessage: 'El nombre es requerido');
      notifyListeners();
      return false;
    }

    if (lastName.isEmpty) {
      _state = _state.copyWith(errorMessage: 'El apellido es requerido');
      notifyListeners();
      return false;
    }

    if (email.isEmpty) {
      _state =
          _state.copyWith(errorMessage: 'El correo institucional es requerido');
      notifyListeners();
      return false;
    }

    if (!_isValidEmail(email)) {
      _state = _state.copyWith(
          errorMessage: 'Ingresa un correo institucional válido');
      notifyListeners();
      return false;
    }

    if (!email.endsWith('@utlvte.edu.ec') &&
        !email.endsWith('@utelvt.edu.ec')) {
      _state = _state.copyWith(
          errorMessage: 'Debe ser un correo institucional de UTELVT');
      notifyListeners();
      return false;
    }

    if (phone.isEmpty) {
      _state =
          _state.copyWith(errorMessage: 'El número de teléfono es requerido');
      notifyListeners();
      return false;
    }

    if (!_isValidPhone(phone)) {
      _state =
          _state.copyWith(errorMessage: 'Ingresa un número de teléfono válido');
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

    if (confirmPassword.isEmpty) {
      _state = _state.copyWith(errorMessage: 'Confirma tu contraseña');
      notifyListeners();
      return false;
    }

    if (password != confirmPassword) {
      _state = _state.copyWith(errorMessage: 'Las contraseñas no coinciden');
      notifyListeners();
      return false;
    }

    return true;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    // Validar que sea un número de teléfono ecuatoriano
    return RegExp(r'^09\d{8}$').hasMatch(phone.replaceAll(' ', ''));
  }
}
