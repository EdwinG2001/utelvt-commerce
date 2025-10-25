# 📝 Ejemplos de Modificación de Controllers

Este documento muestra cómo actualizar tus controllers existentes para usar los repositorios y conectar con la API real.

---

## 🔄 LoginController

### **Antes (Mock)**
```dart
void login(BuildContext context) {
  if (_validateForm()) {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    
    // Simular llamada de red
    Future.delayed(const Duration(seconds: 2), () {
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      
      _navigationController.login();
    });
  }
}
```

### **Después (Con API Real)**
```dart
import '../repositories/user_repository.dart';
import '../services/api_service.dart';

class LoginController extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  // ... resto del código
  
  Future<void> login(BuildContext context) async {
    if (!_validateForm()) return;
    
    try {
      _state = _state.copyWith(isLoading: true, errorMessage: null);
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      final user = await _userRepository.login(
        email: _state.email,
        password: _state.password,
      );
      
      // Actualizar estado con usuario real
      final userManager = context.read<UserManager>();
      final userDataManager = context.read<UserDataManager>();
      
      userManager.setCurrentUser(user);
      userDataManager.setCurrentUser(user.email);
      
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      
      // Navegar a home
      _navigationController.login();
      
      DebugService.info('Login exitoso para ${user.email}', tag: 'LOGIN');
      
    } on ApiException catch (e) {
      // Error específico de la API
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      notifyListeners();
      
      DebugService.error('Error en login: ${e.message}', tag: 'LOGIN');
      
    } catch (e) {
      // Otro tipo de error
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error inesperado. Intenta nuevamente.',
      );
      notifyListeners();
      
      DebugService.error('Error inesperado en login: $e', tag: 'LOGIN');
    }
  }
}
```

---

## 🆕 RegisterController

### **Antes (Mock)**
```dart
void register() {
  if (_validateForm()) {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    
    Future.delayed(const Duration(seconds: 2), () {
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      _showSuccessMessage();
    });
  }
}
```

### **Después (Con API Real)**
```dart
import '../repositories/user_repository.dart';

class RegisterController extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  // ... resto del código
  
  Future<void> register() async {
    if (!_validateForm()) return;
    
    try {
      _state = _state.copyWith(isLoading: true, errorMessage: null);
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      final user = await _userRepository.register(
        firstName: _state.firstName,
        lastName: _state.lastName,
        email: _state.email,
        password: _state.password,
        phone: _state.phone,
      );
      
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      
      // Mostrar éxito y redirigir
      _showSuccessMessage();
      
      DebugService.info('Usuario registrado: ${user.email}', tag: 'REGISTER');
      
    } on ApiException catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      notifyListeners();
      
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error al registrar. Intenta nuevamente.',
      );
      notifyListeners();
    }
  }
}
```

---

## 📦 ProductController

### **Antes (Mock)**
```dart
class ProductController extends ChangeNotifier {
  List<Product> _allProducts = [];
  
  ProductController() {
    _initializeProducts();
  }
  
  void _initializeProducts() {
    _allProducts = [
      const Product(
        id: '1',
        title: 'Laptop HP',
        // ... datos hardcodeados
      ),
      // ... más productos
    ];
  }
}
```

### **Después (Con API Real)**
```dart
import '../repositories/product_repository.dart';

class ProductController extends ChangeNotifier {
  final ProductRepository _productRepository = ProductRepository();
  
  List<Product> _allProducts = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  ProductController() {
    // Cargar productos al inicializar
    loadProducts();
  }
  
  /// Cargar productos desde la API
  Future<void> loadProducts() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      _allProducts = await _productRepository.getProducts();
      
      _isLoading = false;
      notifyListeners();
      
      DebugService.info('Productos cargados: ${_allProducts.length}', tag: 'PRODUCTS');
      
    } on ApiException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
      
      DebugService.error('Error al cargar productos: ${e.message}', tag: 'PRODUCTS');
      
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar productos';
      notifyListeners();
    }
  }
  
  /// Buscar productos
  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      await loadProducts();
      return;
    }
    
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API de búsqueda
      _allProducts = await _productRepository.searchProducts(query);
      
      _isLoading = false;
      notifyListeners();
      
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error en la búsqueda';
      notifyListeners();
    }
  }
  
  /// Filtrar por categoría
  Future<void> filterByCategory(String category) async {
    if (category == 'Todos') {
      await loadProducts();
      return;
    }
    
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      _allProducts = await _productRepository.getProductsByCategory(category);
      
      _isLoading = false;
      notifyListeners();
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Crear nuevo producto (Publicar)
  Future<bool> createProduct({
    required String title,
    required String description,
    required double price,
    required String category,
    required String tag,
    required String imageUrl,
    required String estado,
    required bool isServicio,
    String? extras,
  }) async {
    try {
      final product = Product(
        id: '', // La API asignará el ID
        title: title,
        description: description,
        price: price,
        category: category,
        tag: tag,
        imageUrl: imageUrl,
        estado: estado,
        isServicio: isServicio,
        extras: extras,
        isUsed: tag == 'Usado',
        sellerEmail: null, // La API lo asignará del token
      );
      
      // 🔥 Llamada REAL a la API
      final newProduct = await _productRepository.createProduct(product);
      
      // Agregar a la lista local
      _allProducts.insert(0, newProduct);
      notifyListeners();
      
      DebugService.info('Producto creado: ${newProduct.id}', tag: 'PRODUCTS');
      return true;
      
    } catch (e) {
      DebugService.error('Error al crear producto: $e', tag: 'PRODUCTS');
      return false;
    }
  }
  
  /// Subir imagen de producto
  Future<String?> uploadProductImage(String imagePath) async {
    try {
      // 🔥 Llamada REAL a la API
      final imageUrl = await _productRepository.uploadProductImage(imagePath);
      
      DebugService.info('Imagen subida: $imageUrl', tag: 'PRODUCTS');
      return imageUrl;
      
    } catch (e) {
      DebugService.error('Error al subir imagen: $e', tag: 'PRODUCTS');
      return null;
    }
  }
}
```

---

## 🛒 CartController

### **Antes (Mock - datos locales)**
```dart
class CartController extends ChangeNotifier {
  Map<String, CartItem> _items = {};
  
  void addToCart(Product product, {int quantity = 1}) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(
        product: product,
        quantity: quantity,
      );
    }
    notifyListeners();
  }
}
```

### **Después (Con API Real)**
```dart
import '../repositories/cart_repository.dart';

class CartController extends ChangeNotifier {
  final CartRepository _cartRepository = CartRepository();
  
  List<CartItem> _items = [];
  bool _isLoading = false;
  
  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;
  int get itemCount => _items.length;
  
  double get total => _items.fold(0, (sum, item) => sum + item.total);
  
  /// Cargar carrito desde la API
  Future<void> loadCart() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      _items = await _cartRepository.getCartItems();
      
      _isLoading = false;
      notifyListeners();
      
      DebugService.info('Carrito cargado: ${_items.length} items', tag: 'CART');
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      DebugService.error('Error al cargar carrito: $e', tag: 'CART');
    }
  }
  
  /// Agregar al carrito
  Future<bool> addToCart(String productId, {int quantity = 1}) async {
    try {
      // 🔥 Llamada REAL a la API
      final item = await _cartRepository.addToCart(
        productId: productId,
        quantity: quantity,
      );
      
      // Actualizar lista local
      _items.add(item);
      notifyListeners();
      
      DebugService.info('Producto agregado al carrito', tag: 'CART');
      return true;
      
    } catch (e) {
      DebugService.error('Error al agregar al carrito: $e', tag: 'CART');
      return false;
    }
  }
  
  /// Actualizar cantidad
  Future<void> updateQuantity(String itemId, int newQuantity) async {
    if (newQuantity < 1) return;
    
    try {
      // 🔥 Llamada REAL a la API
      final updatedItem = await _cartRepository.updateCartItem(
        itemId: itemId,
        quantity: newQuantity,
      );
      
      // Actualizar localmente
      final index = _items.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        _items[index] = updatedItem;
        notifyListeners();
      }
      
    } catch (e) {
      DebugService.error('Error al actualizar cantidad: $e', tag: 'CART');
    }
  }
  
  /// Eliminar del carrito
  Future<void> removeFromCart(String itemId) async {
    try {
      // 🔥 Llamada REAL a la API
      await _cartRepository.removeFromCart(itemId);
      
      // Eliminar localmente
      _items.removeWhere((item) => item.id == itemId);
      notifyListeners();
      
      DebugService.info('Item eliminado del carrito', tag: 'CART');
      
    } catch (e) {
      DebugService.error('Error al eliminar del carrito: $e', tag: 'CART');
    }
  }
  
  /// Vaciar carrito
  Future<void> clearCart() async {
    try {
      // 🔥 Llamada REAL a la API
      await _cartRepository.clearCart();
      
      _items.clear();
      notifyListeners();
      
    } catch (e) {
      DebugService.error('Error al vaciar carrito: $e', tag: 'CART');
    }
  }
  
  /// Verificar si un producto está en el carrito
  bool isInCart(String productId) {
    return _items.any((item) => item.productId == productId);
  }
}
```

---

## 📋 OrderController

### **Antes (Mock)**
```dart
class OrderController extends ChangeNotifier {
  List<Order> _orders = [];
  
  OrderController() {
    _initializeOrders();
  }
  
  void _initializeOrders() {
    _orders = [
      Order(
        id: 'ORD-2025-001',
        // ... datos hardcodeados
      ),
    ];
  }
}
```

### **Después (Con API Real)**
```dart
import '../repositories/order_repository.dart';
import '../models/order.dart';

class OrderController extends ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();
  
  List<Order> _orders = [];
  bool _isLoading = false;
  
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  int get orderCount => _orders.length;
  
  List<Order> get completedOrders => 
      _orders.where((o) => o.status == OrderStatus.completed).toList();
  
  List<Order> get cancelledOrders => 
      _orders.where((o) => o.status == OrderStatus.cancelled).toList();
  
  /// Cargar órdenes del usuario
  Future<void> loadOrders() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      _orders = await _orderRepository.getUserOrders();
      
      _isLoading = false;
      notifyListeners();
      
      DebugService.info('Órdenes cargadas: ${_orders.length}', tag: 'ORDERS');
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      DebugService.error('Error al cargar órdenes: $e', tag: 'ORDERS');
    }
  }
  
  /// Crear nueva orden desde el carrito
  Future<Order?> createOrder({
    String? notes,
    String? shippingAddress,
    String? paymentMethod,
  }) async {
    try {
      // 🔥 Llamada REAL a la API
      final order = await _orderRepository.createOrder(
        notes: notes,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      );
      
      // Agregar a la lista local
      _orders.insert(0, order);
      notifyListeners();
      
      DebugService.info('Orden creada: ${order.id}', tag: 'ORDERS');
      return order;
      
    } catch (e) {
      DebugService.error('Error al crear orden: $e', tag: 'ORDERS');
      return null;
    }
  }
  
  /// Actualizar estado de orden
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      // 🔥 Llamada REAL a la API
      final updatedOrder = await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: newStatus,
      );
      
      // Actualizar localmente
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = updatedOrder;
        notifyListeners();
      }
      
      DebugService.info('Estado de orden actualizado', tag: 'ORDERS');
      
    } catch (e) {
      DebugService.error('Error al actualizar estado: $e', tag: 'ORDERS');
    }
  }
  
  /// Filtrar por estado
  Future<void> filterByStatus(OrderStatus status) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      _orders = await _orderRepository.getOrdersByStatus(status);
      
      _isLoading = false;
      notifyListeners();
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

---

## ❤️ FavoritesController

### **Antes (Mock)**
```dart
class FavoritesController extends ChangeNotifier {
  Set<String> _favoriteIds = {};
  
  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }
}
```

### **Después (Con API Real)**
```dart
import '../repositories/favorites_repository.dart';

class FavoritesController extends ChangeNotifier {
  final FavoritesRepository _favoritesRepository = FavoritesRepository();
  
  Set<String> _favoriteIds = {};
  bool _isLoading = false;
  
  Set<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  int get favoriteCount => _favoriteIds.length;
  
  /// Cargar favoritos desde la API
  Future<void> loadFavorites() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      final ids = await _favoritesRepository.getFavoriteIds();
      _favoriteIds = ids.toSet();
      
      _isLoading = false;
      notifyListeners();
      
      DebugService.info('Favoritos cargados: ${_favoriteIds.length}', tag: 'FAVORITES');
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      DebugService.error('Error al cargar favoritos: $e', tag: 'FAVORITES');
    }
  }
  
  /// Alternar favorito
  Future<void> toggleFavorite(String productId) async {
    try {
      // Actualizar UI inmediatamente (optimistic update)
      final wasInFavorites = _favoriteIds.contains(productId);
      if (wasInFavorites) {
        _favoriteIds.remove(productId);
      } else {
        _favoriteIds.add(productId);
      }
      notifyListeners();
      
      // 🔥 Llamada REAL a la API
      if (wasInFavorites) {
        await _favoritesRepository.removeFavorite(productId);
      } else {
        await _favoritesRepository.addFavorite(productId);
      }
      
      DebugService.info('Favorito actualizado', tag: 'FAVORITES');
      
    } catch (e) {
      // Revertir cambio si falla
      if (_favoriteIds.contains(productId)) {
        _favoriteIds.remove(productId);
      } else {
        _favoriteIds.add(productId);
      }
      notifyListeners();
      
      DebugService.error('Error al actualizar favorito: $e', tag: 'FAVORITES');
    }
  }
  
  /// Verificar si es favorito
  bool isFavorite(String productId) {
    return _favoriteIds.contains(productId);
  }
}
```

---

## 🎯 Integración en Screens

### **En HomeScreen** (ejemplo)

```dart
class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    
    // Cargar datos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productController = context.read<ProductController>();
      final favoritesController = context.read<FavoritesController>();
      final cartController = context.read<CartController>();
      
      // Cargar datos desde la API
      productController.loadProducts();
      favoritesController.loadFavorites();
      cartController.loadCart();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer3<ProductController, FavoritesController, CartController>(
      builder: (context, productController, favoritesController, cartController, child) {
        // Mostrar loading
        if (productController.isLoading) {
          return Center(child: CircularProgressIndicator());
        }
        
        // Mostrar error
        if (productController.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(productController.errorMessage!),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => productController.loadProducts(),
                  child: Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        
        // Mostrar productos
        return GridView.builder(...);
      },
    );
  }
}
```

---

## ✅ Checklist de Migración

- [ ] Agregar `import` de repositorios en cada controller
- [ ] Cambiar métodos síncronos a `Future<void>` o `Future<T>`
- [ ] Agregar `async/await` en las llamadas
- [ ] Implementar manejo de errores con `try/catch`
- [ ] Agregar estados de loading (`_isLoading`)
- [ ] Manejar `ApiException` específicamente
- [ ] Actualizar UI para mostrar loading/errores
- [ ] Llamar `loadX()` en `initState` de los screens
- [ ] Probar con Postman antes de conectar Flutter
- [ ] Verificar que los formatos JSON coincidan

---

¡Listo! Con estos ejemplos puedes actualizar todos tus controllers para usar la API real.
