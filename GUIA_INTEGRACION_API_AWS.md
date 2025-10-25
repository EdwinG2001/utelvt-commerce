# 🚀 Guía de Integración con API REST en AWS

## 📋 Resumen

Esta aplicación Flutter ahora está **lista para conectarse con una API REST** alojada en un servidor AWS (EC2, ECS, Lambda + API Gateway, etc.). Ya no necesita Firebase, toda la lógica se maneja desde tu backend.

---

## 🏗️ Arquitectura Implementada

```
┌─────────────────┐
│   Flutter App   │
│   (Frontend)    │
└────────┬────────┘
         │
         │ HTTP/HTTPS
         ↓
┌─────────────────┐
│   API Service   │  ← Servicio centralizado para llamadas HTTP
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│  Repositories   │  ← Capa de acceso a datos
│  - UserRepo     │
│  - ProductRepo  │
│  - CartRepo     │
│  - OrderRepo    │
│  - FavoritesRepo│
└────────┬────────┘
         │
         │ JSON
         ↓
┌─────────────────┐
│  Controllers    │  ← Lógica de negocio + Provider
│  (State Mgmt)   │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│   UI Screens    │  ← Interfaz de usuario
│   + Widgets     │
└─────────────────┘
```

---

## 📦 Estructura de Archivos Creados

### 1. **Configuración**
- `lib/config/api_config.dart` - URLs de endpoints y configuración

### 2. **Servicios**
- `lib/services/api_service.dart` - Cliente HTTP centralizado (GET, POST, PUT, DELETE, Upload)

### 3. **Modelos con Serialización**
- `lib/models/user.dart` - toJson() / fromJson() ✅
- `lib/models/product.dart` - toJson() / fromJson() ✅
- `lib/models/cart_item.dart` - toJson() / fromJson() ✅
- `lib/models/order.dart` - toJson() / fromJson() ✅

### 4. **Repositorios (Capa de Datos)**
- `lib/repositories/user_repository.dart`
- `lib/repositories/product_repository.dart`
- `lib/repositories/cart_repository.dart`
- `lib/repositories/order_repository.dart`
- `lib/repositories/favorites_repository.dart`

---

## 🔧 Pasos para Conectar con tu API AWS

### **Paso 1: Configurar la URL Base**

Abre `lib/config/api_config.dart` y reemplaza la URL:

```dart
class ApiConfig {
  // 🔴 IMPORTANTE: Cambiar esto por tu URL real
  static const String baseUrl = 'https://tu-api.amazonaws.com/api';
  // O si usas EC2:
  // static const String baseUrl = 'http://3.xx.xxx.xxx/api';
  
  // ... resto del código
}
```

### **Paso 2: Verificar Endpoints en tu Backend**

Asegúrate de que tu API tenga estos endpoints implementados:

#### **Autenticación**
```
POST /api/auth/register
POST /api/auth/login
POST /api/auth/logout
POST /api/auth/forgot-password
POST /api/auth/reset-password
```

#### **Usuarios**
```
GET    /api/users/profile
PUT    /api/users/profile/update
```

#### **Productos**
```
GET    /api/products
GET    /api/products/:id
POST   /api/products/create
PUT    /api/products/update/:id
DELETE /api/products/delete/:id
GET    /api/products/search?q=
GET    /api/products/category/:category
GET    /api/products/user  (mis publicaciones)
```

#### **Carrito**
```
GET    /api/cart
POST   /api/cart/add
PUT    /api/cart/update/:itemId
DELETE /api/cart/remove/:itemId
DELETE /api/cart/clear
```

#### **Órdenes**
```
GET  /api/orders/user
GET  /api/orders/:id
POST /api/orders/create
PUT  /api/orders/update-status/:id
```

#### **Favoritos**
```
GET    /api/favorites
POST   /api/favorites/add
DELETE /api/favorites/remove/:productId
POST   /api/favorites/toggle
```

#### **Imágenes**
```
POST   /api/upload/image (multipart/form-data)
DELETE /api/upload/delete/:imageUrl
```

### **Paso 3: Formato de Respuestas JSON**

Tu API debe devolver respuestas en estos formatos:

#### **Login/Register**
```json
{
  "success": true,
  "user": {
    "id": "123",
    "firstName": "Juan",
    "lastName": "Pérez",
    "email": "juan.perez@utlvte.edu.ec",
    "phone": "0987654321",
    "profileImage": "https://...",
    "createdAt": "2025-01-15T10:30:00Z",
    "isVerified": true
  },
  "token": "eyJhbGciOiJIUzI1NiIs..."
}
```

#### **Productos**
```json
{
  "success": true,
  "products": [
    {
      "id": "prod_001",
      "title": "Laptop Dell",
      "description": "Core i5, 8GB RAM",
      "price": 450.00,
      "category": "Tecnología",
      "tag": "Usado",
      "imageUrl": "https://...",
      "isUsed": true,
      "estado": "Excelente",
      "extras": "Cargador incluido",
      "isServicio": false,
      "sellerEmail": "vendedor@utlvte.edu.ec"
    }
  ]
}
```

#### **Carrito**
```json
{
  "success": true,
  "items": [
    {
      "id": "cart_item_001",
      "productId": "prod_001",
      "productTitle": "Laptop Dell",
      "productImage": "https://...",
      "productPrice": 450.00,
      "quantity": 1,
      "addedAt": "2025-01-15T10:30:00Z"
    }
  ]
}
```

#### **Órdenes**
```json
{
  "success": true,
  "orders": [
    {
      "id": "ORD-2025-001",
      "userId": "user_123",
      "items": [
        {
          "productId": "prod_001",
          "productTitle": "Laptop Dell",
          "productImage": "https://...",
          "productPrice": 450.00,
          "quantity": 1
        }
      ],
      "subtotal": 450.00,
      "tax": 0.00,
      "shipping": 5.00,
      "total": 455.00,
      "status": "completed",
      "createdAt": "2025-01-15T10:30:00Z",
      "updatedAt": "2025-01-16T14:20:00Z",
      "notes": "Entrega rápida",
      "shippingAddress": "Av. Principal #123",
      "paymentMethod": "Transferencia"
    }
  ]
}
```

#### **Errores**
```json
{
  "success": false,
  "error": "Email ya registrado",
  "message": "El correo electrónico ya existe en el sistema"
}
```

### **Paso 4: Autenticación con Token JWT**

Tu backend debe:

1. **Al hacer login/register**: Devolver un token JWT
2. **En endpoints protegidos**: Validar header `Authorization: Bearer <token>`

El `ApiService` ya maneja esto automáticamente:
- Guarda el token con `ApiService.setAuthToken(token)`
- Lo envía en headers cuando `requiresAuth: true`
- Lo limpia al hacer logout

### **Paso 5: Ejemplo de Uso en Controllers**

#### **LoginController** (ejemplo simplificado)

```dart
import '../repositories/user_repository.dart';

class LoginController extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  
  Future<void> login(String email, String password) async {
    try {
      _state = _state.copyWith(isLoading: true);
      notifyListeners();
      
      // 🔥 Llamada real a la API
      final user = await _userRepository.login(
        email: email,
        password: password,
      );
      
      // Guardar usuario en estado
      _currentUser = user;
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      
      // Navegar a home
      _navigationController.login();
      
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      notifyListeners();
    }
  }
}
```

#### **ProductController** (ejemplo simplificado)

```dart
import '../repositories/product_repository.dart';

class ProductController extends ChangeNotifier {
  final ProductRepository _productRepository = ProductRepository();
  List<Product> _products = [];
  
  Future<void> loadProducts() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // 🔥 Llamada real a la API
      _products = await _productRepository.getProducts();
      
      _isLoading = false;
      notifyListeners();
      
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  Future<void> createProduct(Product product) async {
    try {
      // 🔥 Llamada real a la API
      final newProduct = await _productRepository.createProduct(product);
      
      _products.add(newProduct);
      notifyListeners();
      
    } catch (e) {
      // Manejar error
    }
  }
}
```

#### **CartController** (ejemplo simplificado)

```dart
import '../repositories/cart_repository.dart';

class CartController extends ChangeNotifier {
  final CartRepository _cartRepository = CartRepository();
  List<CartItem> _items = [];
  
  Future<void> addToCart(String productId) async {
    try {
      // 🔥 Llamada real a la API
      final item = await _cartRepository.addToCart(productId: productId);
      
      _items.add(item);
      notifyListeners();
      
    } catch (e) {
      // Manejar error
    }
  }
  
  Future<void> removeFromCart(String itemId) async {
    try {
      // 🔥 Llamada real a la API
      await _cartRepository.removeFromCart(itemId);
      
      _items.removeWhere((item) => item.id == itemId);
      notifyListeners();
      
    } catch (e) {
      // Manejar error
    }
  }
}
```

---

## 🧪 Testing de la API

### **Opción 1: Usar Postman**

1. Importa los endpoints de `api_config.dart`
2. Prueba cada endpoint manualmente
3. Verifica los formatos JSON

### **Opción 2: Crear datos mock temporales**

Si tu backend no está listo, puedes crear un "fake repository":

```dart
// lib/repositories/mock_product_repository.dart
class MockProductRepository implements ProductRepository {
  @override
  Future<List<Product>> getProducts() async {
    await Future.delayed(Duration(seconds: 1)); // Simular latencia
    
    return [
      Product(
        id: '1',
        title: 'Producto Mock',
        // ...
      ),
    ];
  }
  
  // Implementar otros métodos...
}
```

---

## 🔐 Seguridad

### **HTTPS Obligatorio en Producción**
```dart
static const String baseUrl = 'https://tu-api.amazonaws.com/api';
// ❌ NO usar HTTP en producción
```

### **Validación de Email UTLVTE**

Tu backend debe validar que el email termine en `@utlvte.edu.ec`

### **Tokens con Expiración**

Implementa refresh tokens para renovar sesiones automáticamente.

---

## 📱 Próximos Pasos

### **1. Actualizar Controllers**
- Reemplazar datos mock por llamadas a repositorios
- Agregar manejo de estados (loading, error, success)

### **2. Manejo de Errores Global**
```dart
try {
  await repository.method();
} on ApiException catch (e) {
  if (e.statusCode == 401) {
    // Sesión expirada, redirigir a login
  } else {
    // Mostrar error al usuario
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message)),
    );
  }
}
```

### **3. Estados de Carga**
```dart
class ProductController extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Usar en UI:
  // if (controller.isLoading) CircularProgressIndicator()
}
```

### **4. Offline Support (Opcional)**
- Cachear productos con `shared_preferences`
- Mostrar datos cacheados si no hay conexión

---

## 🎯 Ejemplo Completo: Flujo de Registro

### **1. Usuario llena formulario**
→ `RegisterScreen` → `RegisterController`

### **2. Controller valida y llama al repositorio**
```dart
final user = await _userRepository.register(
  firstName: firstName,
  lastName: lastName,
  email: email,
  password: password,
  phone: phone,
);
```

### **3. Repositorio hace POST a la API**
```dart
POST https://tu-api.com/api/auth/register
Body: { "firstName": "Juan", "email": "juan@utlvte.edu.ec", ... }
```

### **4. Backend responde**
```json
{
  "user": { "id": "123", "firstName": "Juan", ... },
  "token": "eyJhbGc..."
}
```

### **5. Repositorio guarda token y retorna User**
```dart
ApiService.setAuthToken(token);
return User.fromJson(userData);
```

### **6. Controller navega a Login**
```dart
_navigationController.navigateToLogin();
```

---

## ✅ Checklist de Implementación en Backend (AWS)

- [ ] Servidor configurado (EC2, Lambda, etc.)
- [ ] Base de datos MySQL/PostgreSQL/MongoDB
- [ ] Endpoints de autenticación (/register, /login)
- [ ] JWT para autenticación
- [ ] Endpoints de productos (CRUD)
- [ ] Endpoints de carrito
- [ ] Endpoints de órdenes
- [ ] Endpoints de favoritos
- [ ] Upload de imágenes (S3)
- [ ] CORS habilitado para Flutter
- [ ] HTTPS configurado
- [ ] Validación de email @utlvte.edu.ec
- [ ] Logs de errores
- [ ] Rate limiting (protección contra spam)

---

## 📞 Contacto

Si tienes dudas sobre la implementación, revisa los comentarios en el código o consulta la documentación de cada repositorio.

**Happy Coding! 🚀**
