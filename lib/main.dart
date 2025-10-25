import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/theme.dart';
import 'controllers/theme_controller.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/publish_screen.dart';
import 'screens/my_publications_screen.dart';
import 'screens/help_support_screen.dart';
import 'screens/debug_screen.dart';
import 'controllers/navigation_controller.dart';
import 'controllers/login_controller.dart';
import 'controllers/user_controller.dart';
import 'controllers/product_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/order_controller.dart';
import 'controllers/user_manager.dart';
import 'controllers/user_data_manager.dart';
import 'services/error_handler.dart';
import 'services/debug_service.dart';

void main() {
  // Inicializar el manejador de errores
  ErrorHandler.initialize();

  // Log de inicio de la aplicación
  DebugService.info('Aplicación UTLVTE Commerce iniciada');

  runApp(const UTLVTECommerceApp());
}

class UTLVTECommerceApp extends StatelessWidget {
  const UTLVTECommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeController()),
        ChangeNotifierProvider(create: (context) => UserController()),
        ChangeNotifierProvider(create: (context) => UserManager()),
        ChangeNotifierProvider(create: (context) => UserDataManager()),
        ChangeNotifierProvider(create: (context) => NavigationController()),
        ChangeNotifierProvider(create: (context) => ProductController()),
        ChangeNotifierProvider(create: (context) => CartController()),
        ChangeNotifierProvider(create: (context) => FavoritesController()),
        ChangeNotifierProvider(create: (context) => OrderController()),
        ChangeNotifierProxyProvider<UserController, LoginController>(
          create: (context) =>
              LoginController(context.read<NavigationController>()),
          update: (context, userController, previous) {
            final loginController = previous ??
                LoginController(context.read<NavigationController>());
            loginController.setUserController(userController);
            return loginController;
          },
        ),
      ],
      child: Consumer<NavigationController>(
        builder: (context, navigationController, child) {
          return Consumer<ThemeController>(
            builder: (context, themeController, child) {
              return MaterialApp(
                title: 'UTELVT Commerce',
                theme: themeController.isDarkMode
                    ? UTLVTETheme.darkTheme
                    : UTLVTETheme.lightTheme,
                navigatorKey: navigationController.navigatorKey,
                home: const AppNavigator(),
                routes: {
                  '/orders': (context) => const OrdersScreen(),
                  '/favorites': (context) => const FavoritesScreen(),
                  '/cart': (context) => const CartScreen(),
                  '/profile': (context) => const ProfileScreen(),
                  '/publish': (context) => const PublishScreen(),
                  '/my-publications': (context) => const MyPublicationsScreen(),
                  '/help': (context) => const HelpSupportScreen(),
                  '/debug': (context) => const DebugScreen(),
                },
                onUnknownRoute: (settings) {
                  return MaterialPageRoute(
                    builder: (context) => Scaffold(
                      body: Center(
                        child: Text('Ruta no encontrada: ${settings.name}'),
                      ),
                    ),
                  );
                },
                debugShowCheckedModeBanner: false,
              );
            },
          );
        },
      ),
    );
  }
}

class AppNavigator extends StatelessWidget {
  const AppNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationController>(
      builder: (context, navigationController, child) {
        if (navigationController.isLoggedIn) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
