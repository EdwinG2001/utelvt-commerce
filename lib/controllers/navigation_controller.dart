import 'package:flutter/material.dart';

import '../screens/favorites_screen.dart';
import '../screens/my_publications_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/publish_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/login_screen.dart';
import '../services/debug_service.dart';
import '../services/error_handler.dart';

class NavigationController extends ChangeNotifier {
  bool _isLoggedIn = false;
  int _currentIndex = 0;
  // UserController reference removed because it's managed elsewhere when needed.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  bool get isLoggedIn => _isLoggedIn;
  int get currentIndex => _currentIndex;
  GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;

  // setUserController removed; if needed later, reintroduce and use the field.

  void login() {
    _isLoggedIn = true;
    _currentIndex = 0;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _currentIndex = 0;
    notifyListeners();
  }

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Navegación programática
  void navigateToHome() {
    try {
      DebugService.navigation('/home',
          parameters: {'from': 'navigation_controller'});
      _currentIndex = 0;
      notifyListeners();
      DebugService.info('Navegación a home completada', tag: 'NAVIGATION');
    } catch (error, stackTrace) {
      ErrorHandler.handleException(
        error,
        stackTrace,
        context: 'NavigationController.navigateToHome',
      );
    }
  }

  void navigateToProfile() {
    if (!_isLoggedIn) {
      _navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
      return;
    }
    _currentIndex = 4;
    notifyListeners();
  }

  void navigateToFavorites() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  void navigateToMyPublications() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => const MyPublicationsScreen()),
    );
  }

  void navigateToOrders() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => const OrdersScreen()),
    );
  }

  void navigateToPublish() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => const PublishScreen()),
    );
  }

  void navigateToCart() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
  }

  void navigateToLogin() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  // Navegación con animaciones personalizadas
  void navigateWithSlideTransition(BuildContext context, Widget destination) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.ease;

          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: child,
          );
        },
      ),
    );
  }

  // Navegación con fade transition
  void navigateWithFadeTransition(BuildContext context, Widget destination) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  // Limpiar stack de navegación
  void clearNavigationStack() {
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/',
      (route) => false,
    );
  }

  // Verificar si se puede hacer pop
  bool canPop() {
    return _navigatorKey.currentState?.canPop() ?? false;
  }

  // Hacer pop
  void pop() {
    _navigatorKey.currentState?.pop();
  }
}
