import 'package:flutter/material.dart';
import '../models/product.dart';
import 'cart_controller.dart';
import 'favorites_controller.dart';
import 'order_controller.dart';
import '../services/debug_service.dart';
import '../services/error_handler.dart';

class UserDataManager extends ChangeNotifier {
  Map<String, UserData> _userData = {};
  String? _currentUserId;

  String? get currentUserId => _currentUserId;

  // Cambiar usuario actual
  void setCurrentUser(String userId) {
    try {
      DebugService.info('Cambiando usuario actual a: $userId',
          tag: 'USER_DATA');
      _currentUserId = userId;
      if (!_userData.containsKey(userId)) {
        _userData[userId] = UserData();
        DebugService.debug('Nuevo usuario creado en UserDataManager',
            tag: 'USER_DATA');
      }
      notifyListeners();
      DebugService.info('Usuario actual establecido correctamente',
          tag: 'USER_DATA');
    } catch (error, stackTrace) {
      ErrorHandler.handleException(
        error,
        stackTrace,
        context: 'UserDataManager.setCurrentUser',
      );
    }
  }

  // Obtener datos del usuario actual
  UserData? get currentUserData {
    if (_currentUserId == null) return null;
    return _userData[_currentUserId!];
  }

  // Obtener carrito del usuario actual
  CartController get cartController {
    try {
      if (_currentUserId == null) {
        DebugService.error('Intento de acceder al carrito sin usuario logueado',
            tag: 'USER_DATA');
        throw Exception('No hay usuario logueado');
      }
      DebugService.debug('Accediendo al carrito del usuario: $_currentUserId',
          tag: 'USER_DATA');
      return _userData[_currentUserId!]!.cartController;
    } catch (error, stackTrace) {
      ErrorHandler.handleException(
        error,
        stackTrace,
        context: 'UserDataManager.cartController',
      );
      rethrow;
    }
  }

  // Obtener favoritos del usuario actual
  FavoritesController get favoritesController {
    if (_currentUserId == null) {
      throw Exception('No hay usuario logueado');
    }
    return _userData[_currentUserId!]!.favoritesController;
  }

  // Obtener pedidos del usuario actual
  OrderController get orderController {
    if (_currentUserId == null) {
      throw Exception('No hay usuario logueado');
    }
    return _userData[_currentUserId!]!.orderController;
  }

  // Obtener productos del usuario actual
  List<Product> get userProducts {
    if (_currentUserId == null) return [];
    return _userData[_currentUserId!]!.userProducts;
  }

  // Agregar producto del usuario
  void addUserProduct(Product product) {
    if (_currentUserId == null) return;
    _userData[_currentUserId!]!.addUserProduct(product);
    notifyListeners();
  }

  // Actualizar producto del usuario
  void updateUserProduct(Product product) {
    if (_currentUserId == null) return;
    _userData[_currentUserId!]!.updateUserProduct(product);
    notifyListeners();
  }

  // Eliminar producto del usuario
  void removeUserProduct(String productId) {
    if (_currentUserId == null) return;
    _userData[_currentUserId!]!.removeUserProduct(productId);
    notifyListeners();
  }

  // Limpiar datos del usuario actual
  void clearCurrentUserData() {
    if (_currentUserId == null) return;
    _userData[_currentUserId!]!.clear();
    notifyListeners();
  }
}

class UserData {
  final CartController cartController = CartController();
  final FavoritesController favoritesController = FavoritesController();
  final OrderController orderController = OrderController();
  final List<Product> _userProducts = [];

  List<Product> get userProducts => List.from(_userProducts);

  void addUserProduct(Product product) {
    _userProducts.add(product);
  }

  void updateUserProduct(Product product) {
    final index = _userProducts.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _userProducts[index] = product;
    }
  }

  void removeUserProduct(String productId) {
    _userProducts.removeWhere((product) => product.id == productId);
  }

  void clear() {
    cartController.clearCart();
    favoritesController.clearFavorites();
    _userProducts.clear();
  }
}
