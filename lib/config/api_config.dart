/// Configuración centralizada de la API
class ApiConfig {
  // TODO: Reemplazar con la URL de tu servidor AWS
  static const String baseUrl = 'http://tu-servidor-aws.com/api';
  
  // Endpoints de autenticación
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  
  // Endpoints de usuarios
  static const String users = '/users';
  static const String userProfile = '/users/profile';
  static const String updateProfile = '/users/profile/update';
  
  // Endpoints de productos
  static const String products = '/products';
  static const String productById = '/products'; // + /{id}
  static const String createProduct = '/products/create';
  static const String updateProduct = '/products/update'; // + /{id}
  static const String deleteProduct = '/products/delete'; // + /{id}
  static const String searchProducts = '/products/search';
  static const String productsByCategory = '/products/category'; // + /{category}
  
  // Endpoints de favoritos
  static const String favorites = '/favorites';
  static const String addFavorite = '/favorites/add';
  static const String removeFavorite = '/favorites/remove'; // + /{productId}
  
  // Endpoints de carrito
  static const String cart = '/cart';
  static const String addToCart = '/cart/add';
  static const String updateCartItem = '/cart/update'; // + /{itemId}
  static const String removeFromCart = '/cart/remove'; // + /{itemId}
  static const String clearCart = '/cart/clear';
  
  // Endpoints de órdenes
  static const String orders = '/orders';
  static const String createOrder = '/orders/create';
  static const String orderById = '/orders'; // + /{id}
  static const String updateOrderStatus = '/orders/update-status'; // + /{id}
  static const String userOrders = '/orders/user';
  
  // Endpoints de imágenes
  static const String uploadImage = '/upload/image';
  static const String deleteImage = '/upload/delete'; // + /{imageUrl}
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers comunes
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Headers con autenticación
  static Map<String, String> getAuthHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };
}
