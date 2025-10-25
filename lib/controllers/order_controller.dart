import 'package:flutter/material.dart';
import '../models/product.dart';
import 'cart_controller.dart';

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;

  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.notes,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  String get statusText => _getStatusText(status);
  Color get statusColor => _getStatusColor(status);

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pendiente de pago';
      case OrderStatus.paid:
        return 'Pagado';
      case OrderStatus.processing:
        return 'En proceso';
      case OrderStatus.shipped:
        return 'Enviado';
      case OrderStatus.completed:
        return 'Completado';
      case OrderStatus.cancelled:
        return 'Cancelado';
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.paid:
        return Colors.blue;
      case OrderStatus.processing:
        return Colors.purple;
      case OrderStatus.shipped:
        return Colors.cyan;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}

enum OrderStatus {
  pending,
  paid,
  processing,
  shipped,
  completed,
  cancelled,
}

class OrderController extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  int get orderCount => _orders.length;
  List<Order> get pendingOrders => _orders.where((o) => o.status == OrderStatus.pending).toList();
  List<Order> get completedOrders => _orders.where((o) => o.status == OrderStatus.completed).toList();

  OrderController() {
    _initializeOrders();
  }

  void _initializeOrders() {
    // Simular algunos pedidos existentes
    _orders = [
      Order(
        id: 'ORD-2025-001',
        items: [
          CartItem(
            product: const Product(
              id: '3',
              title: 'Café Premium Colombiano',
              description: '500g, tostado artesanal, recién molido.',
              price: 12,
              category: 'Alimentos y bebidas',
              tag: 'Nuevo',
              imageUrl: '',
              estado: 'Nuevo',
              extras: 'Empaque al vacío, Tostado: 15/10/2025',
              isServicio: false
            ),
            quantity: 1,
          ),
        ],
        total: 17.0, // 12 + 5 shipping
        status: OrderStatus.completed,
        createdAt: DateTime(2025, 1, 10),
        updatedAt: DateTime(2025, 1, 12),
      ),
      Order(
        id: 'ORD-2025-002',
        items: [
          CartItem(
            product: const Product(
              id: '2',
              title: 'Laptop i5 8GB - 256GB SSD',
              description: 'Ideal para clases y proyectos.',
              price: 320,
              category: 'Electrónica',
              tag: 'Usado',
              imageUrl: '',
              estado: 'Usado - Muy buen estado',
              extras: 'Batería nueva, Windows 11 Pro activado',
              isServicio: false,
              isUsed: true,
            ),
            quantity: 1,
          ),
        ],
        total: 325.0, // 320 + 5 shipping
        status: OrderStatus.completed,
        createdAt: DateTime(2025, 1, 15),
        updatedAt: DateTime(2025, 1, 18),
      ),
      Order(
        id: 'ORD-2025-003',
        items: [
          CartItem(
            product: const Product(
              id: '15',
              title: 'Auriculares Bluetooth Sony',
              description: 'Cancelación de ruido activa, 30h batería.',
              price: 85,
              category: 'Tecnología y electrónica',
              tag: 'Oferta',
              imageUrl: '',
              estado: 'Nuevo - En caja sellada',
              extras: 'Garantía 1 año, cable USB-C incluido',
              isServicio: false,
              sellerEmail: 'tech.store@utlvte.edu.ec',
            ),
            quantity: 2,
          ),
          CartItem(
            product: const Product(
              id: '8',
              title: 'Mochila Universitaria Impermeable',
              description: 'Compartimento para laptop 15.6", USB port.',
              price: 28,
              category: 'Moda y accesorios',
              tag: 'Popular',
              imageUrl: '',
              estado: 'Nuevo',
              extras: 'Capacidad 25L, Garantía 6 meses',
              isServicio: false,
              sellerEmail: 'accessories@utlvte.edu.ec',
            ),
            quantity: 1,
          ),
        ],
        total: 203.0, // (85*2 + 28) + 5 shipping
        status: OrderStatus.cancelled,
        createdAt: DateTime(2025, 1, 20),
        updatedAt: DateTime(2025, 1, 21),
        notes: 'Cancelado por el comprador - Problema con método de pago',
      ),
    ];
    notifyListeners();
  }

  void createOrder(List<CartItem> items, {String? notes}) {
    final order = Order(
      id: 'ORD-${DateTime.now().year}-${_orders.length + 1}',
      items: List.from(items),
      total: items.fold(0.0, (sum, item) => sum + item.totalPrice) + 5.0, // + shipping
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      notes: notes,
    );
    
    _orders.insert(0, order);
    notifyListeners();
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final orderIndex = _orders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      _orders[orderIndex] = Order(
        id: _orders[orderIndex].id,
        items: _orders[orderIndex].items,
        total: _orders[orderIndex].total,
        status: newStatus,
        createdAt: _orders[orderIndex].createdAt,
        updatedAt: DateTime.now(),
        notes: _orders[orderIndex].notes,
      );
      notifyListeners();
    }
  }

  void cancelOrder(String orderId) {
    updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  void completeOrder(String orderId) {
    updateOrderStatus(orderId, OrderStatus.completed);
  }

  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  List<Order> getOrdersByStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Simular proceso de pago
  Future<void> processPayment(String orderId) async {
    setLoading(true);
    
    // Simular llamada de red
    await Future.delayed(const Duration(seconds: 2));
    
    updateOrderStatus(orderId, OrderStatus.paid);
    setLoading(false);
  }

  // Simular envío
  Future<void> shipOrder(String orderId) async {
    setLoading(true);
    
    // Simular llamada de red
    await Future.delayed(const Duration(seconds: 1));
    
    updateOrderStatus(orderId, OrderStatus.shipped);
    setLoading(false);
  }
}
