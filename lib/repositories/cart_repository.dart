import '../models/cart_item.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import '../services/debug_service.dart';

/// Repositorio para gestionar el carrito de compras mediante la API
class CartRepository {
  /// Obtener items del carrito del usuario actual
  Future<List<CartItem>> getCartItems() async {
    try {
      DebugService.info('Obteniendo items del carrito', tag: 'CART_REPO');
      
      final response = await ApiService.get(
        ApiConfig.cart,
        requiresAuth: true,
      );
      
      final itemsData = response['items'] as List;
      final items = itemsData
          .map((json) => CartItem.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Items del carrito obtenidos: ${items.length}', tag: 'CART_REPO');
      return items;
    } catch (e) {
      DebugService.error('Error al obtener carrito: $e', tag: 'CART_REPO');
      rethrow;
    }
  }
  
  /// Agregar producto al carrito
  Future<CartItem> addToCart({
    required String productId,
    int quantity = 1,
  }) async {
    try {
      DebugService.info('Agregando al carrito: $productId', tag: 'CART_REPO');
      
      final response = await ApiService.post(
        ApiConfig.addToCart,
        body: {
          'productId': productId,
          'quantity': quantity,
        },
        requiresAuth: true,
      );
      
      final itemData = response['item'] as Map<String, dynamic>;
      final item = CartItem.fromJson(itemData);
      
      DebugService.info('Producto agregado al carrito', tag: 'CART_REPO');
      return item;
    } catch (e) {
      DebugService.error('Error al agregar al carrito: $e', tag: 'CART_REPO');
      rethrow;
    }
  }
  
  /// Actualizar cantidad de un item del carrito
  Future<CartItem> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      DebugService.info('Actualizando item del carrito: $itemId', tag: 'CART_REPO');
      
      final response = await ApiService.put(
        '${ApiConfig.updateCartItem}/$itemId',
        body: {'quantity': quantity},
        requiresAuth: true,
      );
      
      final itemData = response['item'] as Map<String, dynamic>;
      final item = CartItem.fromJson(itemData);
      
      DebugService.info('Item actualizado exitosamente', tag: 'CART_REPO');
      return item;
    } catch (e) {
      DebugService.error('Error al actualizar item: $e', tag: 'CART_REPO');
      rethrow;
    }
  }
  
  /// Eliminar item del carrito
  Future<void> removeFromCart(String itemId) async {
    try {
      DebugService.info('Eliminando del carrito: $itemId', tag: 'CART_REPO');
      
      await ApiService.delete(
        '${ApiConfig.removeFromCart}/$itemId',
        requiresAuth: true,
      );
      
      DebugService.info('Item eliminado del carrito', tag: 'CART_REPO');
    } catch (e) {
      DebugService.error('Error al eliminar del carrito: $e', tag: 'CART_REPO');
      rethrow;
    }
  }
  
  /// Vaciar carrito completamente
  Future<void> clearCart() async {
    try {
      DebugService.info('Vaciando carrito', tag: 'CART_REPO');
      
      await ApiService.delete(
        ApiConfig.clearCart,
        requiresAuth: true,
      );
      
      DebugService.info('Carrito vaciado exitosamente', tag: 'CART_REPO');
    } catch (e) {
      DebugService.error('Error al vaciar carrito: $e', tag: 'CART_REPO');
      rethrow;
    }
  }
}
