import 'package:flutter/material.dart';
import 'debug_service.dart';
import '../models/product.dart';

/// Breakpoints específicos para debugging de problemas de carrito y navegación
class DebugBreakpoints {
  /// Breakpoint 1: Antes de agregar producto al carrito
  static void beforeAddToCart(Product product, BuildContext context) {
    DebugService.info('=== BREAKPOINT 1: ANTES DE AGREGAR AL CARRITO ===',
        tag: 'BREAKPOINT');
    DebugService.info('Producto: ${product.title}', tag: 'BREAKPOINT');
    DebugService.info('ID: ${product.id}', tag: 'BREAKPOINT');
    DebugService.info('Precio: \$${product.price}', tag: 'BREAKPOINT');
    DebugService.info('Categoría: ${product.category}', tag: 'BREAKPOINT');
    DebugService.info('Context mounted: ${context.mounted}', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 2: Después de agregar producto al carrito
  static void afterAddToCart(Product product, int cartItemCount) {
    DebugService.info('=== BREAKPOINT 2: DESPUÉS DE AGREGAR AL CARRITO ===',
        tag: 'BREAKPOINT');
    DebugService.info('Producto agregado: ${product.title}', tag: 'BREAKPOINT');
    DebugService.info('Total items en carrito: $cartItemCount',
        tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 3: Antes de navegar al home
  static void beforeNavigateToHome() {
    DebugService.info('=== BREAKPOINT 3: ANTES DE NAVEGAR AL HOME ===',
        tag: 'BREAKPOINT');
    DebugService.info('Iniciando navegación al home', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 4: Después de navegar al home
  static void afterNavigateToHome() {
    DebugService.info('=== BREAKPOINT 4: DESPUÉS DE NAVEGAR AL HOME ===',
        tag: 'BREAKPOINT');
    DebugService.info('Navegación al home completada', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 5: Error en el proceso
  static void onError(Object error, StackTrace stackTrace, String context) {
    DebugService.error('=== BREAKPOINT 5: ERROR DETECTADO ===',
        tag: 'BREAKPOINT');
    DebugService.error('Contexto: $context', tag: 'BREAKPOINT');
    DebugService.error('Error: $error', tag: 'BREAKPOINT');
    DebugService.error('Stack Trace: $stackTrace', tag: 'BREAKPOINT');
    DebugService.error('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 6: Estado del carrito
  static void cartState(List<CartItem> items) {
    DebugService.info('=== BREAKPOINT 6: ESTADO DEL CARRITO ===',
        tag: 'BREAKPOINT');
    DebugService.info('Total items: ${items.length}', tag: 'BREAKPOINT');
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      DebugService.info('Item $i: ${item.product.title} x${item.quantity}',
          tag: 'BREAKPOINT');
    }
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 7: Estado del usuario
  static void userState(String? userId, bool isLoggedIn) {
    DebugService.info('=== BREAKPOINT 7: ESTADO DEL USUARIO ===',
        tag: 'BREAKPOINT');
    DebugService.info('Usuario ID: $userId', tag: 'BREAKPOINT');
    DebugService.info('Logueado: $isLoggedIn', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 8: Widget lifecycle
  static void widgetLifecycle(String widgetName, String lifecycle) {
    DebugService.info('=== BREAKPOINT 8: WIDGET LIFECYCLE ===',
        tag: 'BREAKPOINT');
    DebugService.info('Widget: $widgetName', tag: 'BREAKPOINT');
    DebugService.info('Lifecycle: $lifecycle', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 9: Provider state change
  static void providerStateChange(String providerName, String change) {
    DebugService.info('=== BREAKPOINT 9: PROVIDER STATE CHANGE ===',
        tag: 'BREAKPOINT');
    DebugService.info('Provider: $providerName', tag: 'BREAKPOINT');
    DebugService.info('Cambio: $change', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }

  /// Breakpoint 10: Memory usage
  static void memoryUsage() {
    DebugService.info('=== BREAKPOINT 10: MEMORIA ===', tag: 'BREAKPOINT');
    // Aquí podrías agregar información de memoria si es necesario
    DebugService.info('Memoria: Verificar en Debug Console', tag: 'BREAKPOINT');
    DebugService.info('===============================================',
        tag: 'BREAKPOINT');
  }
}

/// Clase para representar un item del carrito
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get totalPrice => product.price * quantity;
}
