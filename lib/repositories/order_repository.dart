import '../models/order.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import '../services/debug_service.dart';

/// Repositorio para gestionar órdenes mediante la API
class OrderRepository {
  /// Obtener todas las órdenes del usuario actual
  Future<List<Order>> getUserOrders() async {
    try {
      DebugService.info('Obteniendo órdenes del usuario', tag: 'ORDER_REPO');
      
      final response = await ApiService.get(
        ApiConfig.userOrders,
        requiresAuth: true,
      );
      
      final ordersData = response['orders'] as List;
      final orders = ordersData
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Órdenes obtenidas: ${orders.length}', tag: 'ORDER_REPO');
      return orders;
    } catch (e) {
      DebugService.error('Error al obtener órdenes: $e', tag: 'ORDER_REPO');
      rethrow;
    }
  }
  
  /// Obtener orden por ID
  Future<Order> getOrderById(String orderId) async {
    try {
      DebugService.info('Obteniendo orden: $orderId', tag: 'ORDER_REPO');
      
      final response = await ApiService.get(
        '${ApiConfig.orderById}/$orderId',
        requiresAuth: true,
      );
      
      final orderData = response['order'] as Map<String, dynamic>;
      final order = Order.fromJson(orderData);
      
      DebugService.info('Orden obtenida exitosamente', tag: 'ORDER_REPO');
      return order;
    } catch (e) {
      DebugService.error('Error al obtener orden: $e', tag: 'ORDER_REPO');
      rethrow;
    }
  }
  
  /// Crear nueva orden desde el carrito
  Future<Order> createOrder({
    String? notes,
    String? shippingAddress,
    String? paymentMethod,
  }) async {
    try {
      DebugService.info('Creando nueva orden', tag: 'ORDER_REPO');
      
      final body = <String, dynamic>{};
      if (notes != null) body['notes'] = notes;
      if (shippingAddress != null) body['shippingAddress'] = shippingAddress;
      if (paymentMethod != null) body['paymentMethod'] = paymentMethod;
      
      final response = await ApiService.post(
        ApiConfig.createOrder,
        body: body,
        requiresAuth: true,
      );
      
      final orderData = response['order'] as Map<String, dynamic>;
      final order = Order.fromJson(orderData);
      
      DebugService.info('Orden creada exitosamente: ${order.id}', tag: 'ORDER_REPO');
      return order;
    } catch (e) {
      DebugService.error('Error al crear orden: $e', tag: 'ORDER_REPO');
      rethrow;
    }
  }
  
  /// Actualizar estado de una orden
  Future<Order> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? notes,
  }) async {
    try {
      DebugService.info('Actualizando estado de orden: $orderId', tag: 'ORDER_REPO');
      
      final body = <String, dynamic>{
        'status': newStatus.name,
      };
      if (notes != null) body['notes'] = notes;
      
      final response = await ApiService.put(
        '${ApiConfig.updateOrderStatus}/$orderId',
        body: body,
        requiresAuth: true,
      );
      
      final orderData = response['order'] as Map<String, dynamic>;
      final order = Order.fromJson(orderData);
      
      DebugService.info('Estado de orden actualizado exitosamente', tag: 'ORDER_REPO');
      return order;
    } catch (e) {
      DebugService.error('Error al actualizar estado: $e', tag: 'ORDER_REPO');
      rethrow;
    }
  }
  
  /// Obtener órdenes filtradas por estado
  Future<List<Order>> getOrdersByStatus(OrderStatus status) async {
    try {
      DebugService.info('Obteniendo órdenes con estado: ${status.name}', tag: 'ORDER_REPO');
      
      final response = await ApiService.get(
        ApiConfig.userOrders,
        queryParameters: {'status': status.name},
        requiresAuth: true,
      );
      
      final ordersData = response['orders'] as List;
      final orders = ordersData
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Órdenes filtradas obtenidas: ${orders.length}', tag: 'ORDER_REPO');
      return orders;
    } catch (e) {
      DebugService.error('Error al obtener órdenes filtradas: $e', tag: 'ORDER_REPO');
      rethrow;
    }
  }
}
