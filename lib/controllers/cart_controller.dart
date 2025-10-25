import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/product.dart';
import '../services/debug_service.dart';
import '../services/error_handler.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get totalPrice => product.price * quantity;
}

class CartController extends ChangeNotifier {
  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get shipping => subtotal > 0 ? 5.0 : 0.0;
  double get total => subtotal + shipping;
  bool get isEmpty => _cartItems.isEmpty;

  Future<bool> sendCartByEmail(String buyerEmail) async {
    try {
      // Agrupar productos por vendedor
      final Map<String?, List<CartItem>> itemsBySeller = {};
      for (var item in _cartItems) {
        final sellerEmail = item.product.sellerEmail ?? 'No especificado';
        itemsBySeller.putIfAbsent(sellerEmail, () => []).add(item);
      }

      // Construir el cuerpo del correo
      String emailBody = 'Detalles de tu carrito de compras:\n\n';

      itemsBySeller.forEach((sellerEmail, items) {
        emailBody += '=== Productos de: $sellerEmail ===\n';
        for (var item in items) {
          emailBody += '${item.product.title}\n';
          emailBody += 'Precio: \$${item.product.price}\n';
          emailBody += 'Cantidad: ${item.quantity}\n';
          emailBody += 'Subtotal: \$${item.totalPrice}\n\n';
        }
        emailBody += '---\n\n';
      });

      emailBody += 'Total del carrito: \$${total.toStringAsFixed(2)}\n';
      emailBody +=
          '\nPor favor, contacta a los vendedores directamente para coordinar la compra.';

      // Construir URL para el cliente de correo
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: buyerEmail,
        queryParameters: {
          'subject': 'Detalles de tu carrito - UTLVTE Commerce',
          'body': emailBody,
        },
      );

      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  void addToCart(Product product) {
    try {
      DebugService.info(
          'Agregando producto al carrito: ${product.title} (ID: ${product.id})',
          tag: 'CART');

      final existingItemIndex = _cartItems.indexWhere(
        (item) => item.product.id == product.id,
      );

      if (existingItemIndex != -1) {
        _cartItems[existingItemIndex].quantity++;
        DebugService.debug(
            'Producto existente, incrementando cantidad a ${_cartItems[existingItemIndex].quantity}',
            tag: 'CART');
      } else {
        _cartItems.add(CartItem(product: product));
        DebugService.debug('Nuevo producto agregado al carrito', tag: 'CART');
      }

      DebugService.info(
          'Carrito actualizado: ${_cartItems.length} items, total: $itemCount',
          tag: 'CART');
      notifyListeners();
    } catch (error, stackTrace) {
      ErrorHandler.handleException(
        error,
        stackTrace,
        context: 'CartController.addToCart',
      );
    }
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final itemIndex = _cartItems.indexWhere(
      (item) => item.product.id == productId,
    );

    if (itemIndex != -1) {
      _cartItems[itemIndex].quantity = quantity;
      notifyListeners();
    }
  }

  void incrementQuantity(String productId) {
    final itemIndex = _cartItems.indexWhere(
      (item) => item.product.id == productId,
    );

    if (itemIndex != -1) {
      _cartItems[itemIndex].quantity++;
      notifyListeners();
    }
  }

  void decrementQuantity(String productId) {
    final itemIndex = _cartItems.indexWhere(
      (item) => item.product.id == productId,
    );

    if (itemIndex != -1) {
      if (_cartItems[itemIndex].quantity > 1) {
        _cartItems[itemIndex].quantity--;
      } else {
        _cartItems.removeAt(itemIndex);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  bool isInCart(String productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  int getProductQuantity(String productId) {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => CartItem(
          product: Product(
        id: '',
        title: '',
        description: '',
        price: 0,
        category: '',
        tag: '',
        imageUrl: '',
        estado: 'No disponible',
        isServicio: false,
      )),
    );
    return item.quantity;
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Simular proceso de checkout
  Future<void> checkout() async {
    setLoading(true);

    // Simular llamada de red
    await Future.delayed(const Duration(seconds: 2));

    // Aquí se procesaría el pago
    clearCart();
    setLoading(false);
  }

  /// Genera el cuerpo del email agrupando productos por vendedor.
  /// Cada [Product] debe contener en su campo `extras` o `estado` los datos del vendedor
  /// (temporal mientras no haya un modelo de vendedor separado).
  String generateEmailBody() {
    if (_cartItems.isEmpty) return '';

    // Aquí asumimos que product.extras contiene "Vendedor:Nombre|Email:...|Tel:..." u otra info.
    // Para la versión beta agruparemos por product.estado (como placeholder de vendedor).
    final Map<String, List<CartItem>> bySeller = {};
    for (final item in _cartItems) {
      final sellerKey = item.product.estado.isNotEmpty
          ? item.product.estado
          : 'Vendedor desconocido';
      bySeller.putIfAbsent(sellerKey, () => []).add(item);
    }

    final buffer = StringBuffer();
    for (final entry in bySeller.entries) {
      buffer.writeln('Vendedor: ${entry.key}');
      buffer.writeln();
      for (final item in entry.value) {
        buffer.writeln('Producto: ${item.product.title}');
        buffer.writeln('Descripción: ${item.product.description}');
        buffer.writeln('Cantidad: ${item.quantity}');
        buffer.writeln(
            'Precio unitario: \$${item.product.price.toStringAsFixed(2)}');
        buffer.writeln('Total: \$${item.totalPrice.toStringAsFixed(2)}');
        buffer.writeln();
      }
      buffer.writeln('-------');
      buffer.writeln();
    }

    buffer.writeln('Subtotal: \$${subtotal.toStringAsFixed(2)}');
    buffer.writeln('Envío: \$${shipping.toStringAsFixed(2)}');
    buffer.writeln('Total: \$${total.toStringAsFixed(2)}');

    return buffer.toString();
  }

  /// Intenta abrir el cliente de correo con asunto y cuerpo prellenados.
  Future<void> sendEmailViaClient(
      {required String subject, required String body}) async {
    final uri = Uri(
      scheme: 'mailto',
      path: '',
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );

    final url = uri.toString();
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // Si no se puede abrir el cliente, no hacemos nada aquí; la UI puede manejar fallback.
      throw Exception('No se pudo abrir el cliente de correo');
    }
  }
}
