# 📐 Diagrama de Arquitectura - UTLVTE Commerce

## 🏗️ Arquitectura Completa del Sistema

```
┌─────────────────────────────────────────────────────────────────────┐
│                          FLUTTER APP (FRONTEND)                       │
│                                                                       │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                     UI Layer (Screens/Widgets)                  │ │
│  │  LoginScreen | HomeScreen | CartScreen | OrdersScreen | etc.   │ │
│  └──────────────────────────────┬─────────────────────────────────┘ │
│                                 │                                     │
│                                 ↓                                     │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │              State Management (Provider/Controllers)            │ │
│  │  LoginController | ProductController | CartController | etc.   │ │
│  └──────────────────────────────┬─────────────────────────────────┘ │
│                                 │                                     │
│                                 ↓                                     │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                    Repository Layer                             │ │
│  │  UserRepo | ProductRepo | CartRepo | OrderRepo | FavoritesRepo │ │
│  └──────────────────────────────┬─────────────────────────────────┘ │
│                                 │                                     │
│                                 ↓                                     │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                    ApiService (HTTP Client)                     │ │
│  │      GET | POST | PUT | DELETE | Upload (Multipart)            │ │
│  └──────────────────────────────┬─────────────────────────────────┘ │
│                                 │                                     │
└─────────────────────────────────┼─────────────────────────────────────┘
                                  │
                                  │ HTTPS (JSON)
                                  │
┌─────────────────────────────────▼─────────────────────────────────────┐
│                          AWS CLOUD (BACKEND)                          │
│                                                                       │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                    API Gateway / Load Balancer                  │ │
│  │                  (HTTPS, CORS, Rate Limiting)                   │ │
│  └──────────────────────────────┬─────────────────────────────────┘ │
│                                 │                                     │
│                                 ↓                                     │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                     REST API Server                             │ │
│  │         (Node.js/Express | Python/Flask | PHP/Laravel)          │ │
│  │  ┌───────────────────────────────────────────────────────────┐ │ │
│  │  │  Routes:                                                   │ │ │
│  │  │  POST /api/auth/register                                   │ │ │
│  │  │  POST /api/auth/login                                      │ │ │
│  │  │  GET  /api/products                                        │ │ │
│  │  │  POST /api/cart/add                                        │ │ │
│  │  │  POST /api/orders/create                                   │ │ │
│  │  │  ... (ver api_config.dart)                                 │ │ │
│  │  └───────────────────────────────────────────────────────────┘ │ │
│  │  ┌───────────────────────────────────────────────────────────┐ │ │
│  │  │  Middleware:                                               │ │ │
│  │  │  - JWT Verification                                        │ │ │
│  │  │  - Input Validation                                        │ │ │
│  │  │  - Error Handling                                          │ │ │
│  │  └───────────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────┬─────────────────────────────────┘ │
│                                 │                                     │
│                                 ↓                                     │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                     Database Layer                              │ │
│  │                  (MySQL/PostgreSQL on RDS)                      │ │
│  │  ┌───────────────────────────────────────────────────────────┐ │ │
│  │  │  Tables:                                                   │ │ │
│  │  │  - users                                                   │ │ │
│  │  │  - products                                                │ │ │
│  │  │  - cart_items                                              │ │ │
│  │  │  - orders                                                  │ │ │
│  │  │  - order_items                                             │ │ │
│  │  │  - favorites                                               │ │ │
│  │  └───────────────────────────────────────────────────────────┘ │ │
│  │  ┌───────────────────────────────────────────────────────────┐ │ │
│  │  │  Stored Procedures:                                        │ │ │
│  │  │  - sp_create_user                                          │ │ │
│  │  │  - sp_add_to_cart                                          │ │ │
│  │  │  - sp_create_order_from_cart                               │ │ │
│  │  │  - sp_get_products                                         │ │ │
│  │  └───────────────────────────────────────────────────────────┘ │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                       │
│  ┌────────────────────────────────────────────────────────────────┐ │
│  │                     AWS S3 (Image Storage)                      │ │
│  │  /products/prod-001.jpg                                         │ │
│  │  /profiles/user-123.jpg                                         │ │
│  │  (Servido via CloudFront CDN)                                   │ │
│  └────────────────────────────────────────────────────────────────┘ │
│                                                                       │
└───────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Flujo de Datos: Ejemplo de Login

```
┌─────────────┐
│   Usuario   │
│ Ingresa     │
│ credenciales│
└──────┬──────┘
       │
       ↓
┌───────────────────┐
│  LoginScreen      │  1. Captura email/password
│  (UI)             │
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│ LoginController   │  2. Valida formato
│                   │  3. Llama a repository
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│ UserRepository    │  4. Prepara request
│  .login()         │
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│  ApiService       │  5. HTTP POST request
│  .post()          │     Body: { email, password }
└──────┬────────────┘
       │
       │ HTTPS
       ↓
┌───────────────────┐
│ AWS API Gateway   │  6. CORS, Rate Limiting
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│  Backend Server   │  7. Valida credenciales
│  POST /auth/login │  8. Consulta DB
│                   │  9. Genera JWT token
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│  MySQL Database   │  10. SELECT * FROM users
│                   │      WHERE email = ?
└──────┬────────────┘
       │
       │ Result
       ↓
┌───────────────────┐
│  Backend          │  11. Response JSON:
│                   │      { user: {...}, token: "..." }
└──────┬────────────┘
       │
       │ JSON
       ↓
┌───────────────────┐
│  ApiService       │  12. Parsea response
│                   │  13. Guarda token
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│ UserRepository    │  14. User.fromJson()
│                   │  15. Retorna User object
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│ LoginController   │  16. Actualiza estado
│                   │  17. Navega a Home
└──────┬────────────┘
       │
       ↓
┌───────────────────┐
│   HomeScreen      │  18. Usuario logueado ✅
│   (Muestra datos) │
└───────────────────┘
```

---

## 🛒 Flujo de Datos: Agregar al Carrito

```
┌──────────────┐
│   Usuario    │  1. Click "Agregar al carrito"
│  (UI)        │
└──────┬───────┘
       │
       ↓
┌──────────────┐
│ ProductCard  │  2. Evento onAddToCart()
│ (Widget)     │
└──────┬───────┘
       │
       ↓
┌──────────────┐
│ CartController│ 3. Llama addToCart(productId)
│               │
└──────┬───────┘
       │
       ↓
┌──────────────┐
│ CartRepository│ 4. Llama API
│  .addToCart() │
└──────┬───────┘
       │
       ↓
┌──────────────┐
│  ApiService  │  5. POST /api/cart/add
│              │     Headers: Authorization: Bearer token
│              │     Body: { productId, quantity: 1 }
└──────┬───────┘
       │
       │ HTTPS
       ↓
┌──────────────┐
│  Backend     │  6. Verifica JWT token
│              │  7. Valida producto existe
│              │  8. Inserta/actualiza en cart_items
└──────┬───────┘
       │
       ↓
┌──────────────┐
│  Database    │  9. INSERT INTO cart_items
│              │     o UPDATE quantity si ya existe
└──────┬───────┘
       │
       │ Success
       ↓
┌──────────────┐
│  Backend     │  10. Response:
│              │      { item: { id, productId, ... } }
└──────┬───────┘
       │
       │ JSON
       ↓
┌──────────────┐
│ CartRepository│ 11. CartItem.fromJson()
│              │  12. Retorna CartItem
└──────┬───────┘
       │
       ↓
┌──────────────┐
│ CartController│ 13. Agrega a lista local
│              │  14. notifyListeners()
└──────┬───────┘
       │
       ↓
┌──────────────┐
│   UI         │  15. Consumer rebuild
│ ProductCard  │  16. Botón cambia a "Agregado" ✅
│              │  17. Badge del carrito +1
└──────────────┘
```

---

## 📦 Flujo de Datos: Crear Orden

```
┌──────────────┐
│   Usuario    │  1. Click "Proceder al pago"
│  CartScreen  │
└──────┬───────┘
       │
       ↓
┌──────────────┐
│OrderController│ 2. Llama createOrder()
│               │
└──────┬───────┘
       │
       ↓
┌──────────────┐
│OrderRepository│ 3. POST /api/orders/create
│  .createOrder()│
└──────┬───────┘
       │
       ↓
┌──────────────┐
│  Backend     │  4. Inicia transacción DB
│              │  5. Calcula subtotal desde cart_items
│              │  6. Genera order_number (ORD-2025-001)
│              │  7. INSERT INTO orders
│              │  8. Copia cart_items → order_items
│              │  9. DELETE FROM cart_items
│              │  10. COMMIT transacción
└──────┬───────┘
       │
       ↓
┌──────────────┐
│  Database    │  Orden creada + carrito vaciado
└──────┬───────┘
       │
       │ Success
       ↓
┌──────────────┐
│  Backend     │  11. Response:
│              │      { order: { id, items, total, ... } }
└──────┬───────┘
       │
       │ JSON
       ↓
┌──────────────┐
│OrderRepository│ 12. Order.fromJson()
│              │  13. Retorna Order
└──────┬───────┘
       │
       ↓
┌──────────────┐
│OrderController│ 14. Agrega a _orders
│              │  15. notifyListeners()
└──────┬───────┘
       │
       ↓
┌──────────────┐
│CartController│ 16. clearCart() local
│              │  17. notifyListeners()
└──────┬───────┘
       │
       ↓
┌──────────────┐
│   UI         │  18. Navegación a OrdersScreen
│ OrdersScreen │  19. Muestra orden creada ✅
└──────────────┘
```

---

## 🔐 Autenticación JWT

```
┌────────────────────────────────────────────────────────────┐
│                     LOGIN EXITOSO                          │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  Backend genera JWT:                                       │
│  ┌──────────────────────────────────────────────────────┐ │
│  │ Header:                                              │ │
│  │   { "alg": "HS256", "typ": "JWT" }                   │ │
│  │                                                      │ │
│  │ Payload:                                             │ │
│  │   { "userId": "123", "email": "...", "exp": ... }   │ │
│  │                                                      │ │
│  │ Signature:                                           │ │
│  │   HMACSHA256(header + payload, SECRET_KEY)           │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                            │
│  Token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."         │
│                                                            │
└──────────────────────────┬─────────────────────────────────┘
                           │
                           ↓
┌────────────────────────────────────────────────────────────┐
│               FLUTTER (ApiService)                         │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  1. ApiService.setAuthToken(token)                         │
│  2. Guarda en variable estática _authToken                 │
│                                                            │
│  En cada request protegido:                                │
│  ┌──────────────────────────────────────────────────────┐ │
│  │ Headers:                                             │ │
│  │   Authorization: Bearer eyJhbGciOiJIUzI1NiIs...      │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                            │
└──────────────────────────┬─────────────────────────────────┘
                           │
                           ↓
┌────────────────────────────────────────────────────────────┐
│               BACKEND (Middleware)                         │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  1. Extrae token del header Authorization                  │
│  2. Verifica firma con SECRET_KEY                          │
│  3. Verifica expiración                                    │
│  4. Extrae userId del payload                              │
│  5. Agrega userId a req.user                               │
│  6. Continúa con el endpoint                               │
│                                                            │
│  Si falla → 401 Unauthorized                               │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

---

## 📱 Componentes del Sistema

### **Frontend (Flutter)**
- **UI Layer**: Screens + Widgets
- **State Management**: Provider + Controllers
- **Data Layer**: Repositories
- **Network**: ApiService + http package

### **Backend (AWS)**
- **Server**: EC2/Lambda + Node.js/Python/PHP
- **Database**: RDS (MySQL/PostgreSQL)
- **Storage**: S3 + CloudFront
- **Security**: JWT + bcrypt + SSL

### **Comunicación**
- **Protocol**: HTTPS/TLS
- **Format**: JSON
- **Auth**: JWT Bearer Token
- **Upload**: Multipart/form-data

---

## ✅ Puntos Clave

1. **Separación de Responsabilidades**
   - UI no conoce la API directamente
   - Controllers usan Repositories
   - Repositories usan ApiService
   - ApiService maneja HTTP

2. **Seguridad**
   - HTTPS obligatorio en producción
   - JWT tokens con expiración
   - Validación en cliente Y servidor
   - Passwords hasheadas con bcrypt

3. **Escalabilidad**
   - Backend puede escalar horizontalmente
   - Base de datos optimizada con índices
   - CDN para imágenes estáticas
   - Cache en backend (Redis)

4. **Mantenibilidad**
   - Código organizado por capas
   - Fácil agregar nuevos endpoints
   - Testing independiente de cada capa
   - Logs centralizados

---

**¡Arquitectura completa y lista para producción! 🚀**
