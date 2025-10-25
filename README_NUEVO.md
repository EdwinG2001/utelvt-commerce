# 🛍️ UTLVTE Commerce

Aplicación de comercio electrónico para la comunidad UTLVTE con arquitectura moderna conectada a API REST en AWS.

---

## 🎯 Características Principales

### **Para Usuarios**
- 🔐 Registro e inicio de sesión con email institucional (@utlvte.edu.ec)
- 🛍️ Explorar productos por categorías (Moda, Tecnología, Alimentos, Varios)
- 🔍 Búsqueda inteligente de productos
- 🛒 Carrito de compras con gestión de cantidades
- ❤️ Lista de favoritos
- 📦 Historial de compras con seguimiento de estados
- 📝 Publicar productos nuevos o usados
- 👤 Gestión de perfil personal
- 🌓 Modo claro/oscuro

### **Para Desarrolladores**
- ✅ Arquitectura limpia por capas (UI → Controllers → Repositories → API)
- ✅ State management con Provider
- ✅ Modelos con serialización JSON (toJson/fromJson)
- ✅ Repositorios listos para conectar con API REST
- ✅ Manejo centralizado de errores y debugging
- ✅ Preparado para AWS (EC2, Lambda, RDS, S3)

---

## 📦 Requisitos

### **Frontend (Flutter)**
- Flutter SDK ^3.0.0
- Dart SDK ^3.0.0

### **Backend (Opcional - ver documentación)**
- Node.js 18+ / Python 3.9+ / PHP 8+
- MySQL 8+ / PostgreSQL 14+
- AWS Account (EC2, RDS, S3)

---

## 🚀 Instalación y Configuración

### **1. Clonar el repositorio**
```bash
git clone https://github.com/tu-usuario/utlvte-commerce.git
cd utlvte-commerce
```

### **2. Instalar dependencias**
```bash
flutter pub get
```

### **3. Configurar API (cuando esté lista)**
Editar `lib/config/api_config.dart`:
```dart
static const String baseUrl = 'https://tu-servidor-aws.com/api';
```

### **4. Ejecutar la app**
```bash
flutter run
```

---

## 📂 Estructura del Proyecto

```
lib/
├── config/
│   └── api_config.dart          # Configuración de endpoints
├── controllers/                 # State management (Provider)
│   ├── cart_controller.dart
│   ├── product_controller.dart
│   ├── order_controller.dart
│   └── ...
├── models/                      # Modelos de datos
│   ├── user.dart
│   ├── product.dart
│   ├── cart_item.dart
│   ├── order.dart
│   └── ...
├── repositories/                # Capa de acceso a datos (API)
│   ├── user_repository.dart
│   ├── product_repository.dart
│   ├── cart_repository.dart
│   ├── order_repository.dart
│   └── favorites_repository.dart
├── screens/                     # Pantallas de la app
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── cart_screen.dart
│   └── ...
├── services/                    # Servicios centralizados
│   ├── api_service.dart         # Cliente HTTP
│   ├── debug_service.dart
│   └── error_handler.dart
├── theme/                       # Tema y colores
│   ├── colors.dart
│   └── theme.dart
├── widgets/                     # Widgets reutilizables
│   ├── product_card.dart
│   ├── custom_text_field.dart
│   └── ...
└── main.dart                    # Punto de entrada
```

---

## 📚 Documentación

### **Guías Principales**
- 📖 [Guía de Integración con API AWS](GUIA_INTEGRACION_API_AWS.md)
- 📖 [Ejemplos de Controllers](EJEMPLOS_CONTROLLERS_API.md)
- 📖 [Estructura de Base de Datos](DATABASE_ESTRUCTURA.md)
- 📖 [Diagrama de Arquitectura](DIAGRAMA_ARQUITECTURA.md)
- 📖 [Ejemplo Backend Node.js](EJEMPLO_BACKEND_NODEJS.md)
- 📖 [Resumen de Integración](RESUMEN_INTEGRACION_API.md)

---

## 🏗️ Arquitectura

```
Flutter App (Frontend)
    ↓
Controllers (Provider State Management)
    ↓
Repositories (Data Access Layer)
    ↓
ApiService (HTTP Client)
    ↓
AWS Backend (REST API)
    ↓
MySQL/PostgreSQL Database
```

**Beneficios:**
- Separación clara de responsabilidades
- Código testeable y mantenible
- Fácil cambio de backend sin modificar UI
- Escalable horizontal y verticalmente

---

## 🔐 Seguridad

- ✅ Autenticación JWT (Bearer Token)
- ✅ Validación de email institucional (@utlvte.edu.ec)
- ✅ Passwords hasheadas con bcrypt
- ✅ HTTPS obligatorio en producción
- ✅ Manejo seguro de tokens
- ✅ Timeouts configurados (30 segundos)

---

## 🛠️ Tecnologías Utilizadas

### **Frontend**
- Flutter 3.x
- Dart 3.x
- Provider (State Management)
- http (Requests HTTP)
- Google Fonts
- Image Picker

### **Backend (Recomendado)**
- Node.js + Express / Python + Flask / PHP + Laravel
- MySQL / PostgreSQL
- JWT (Authentication)
- bcrypt (Password Hashing)
- AWS EC2 / Lambda
- AWS RDS (Database)
- AWS S3 (Image Storage)

---

## 📊 Endpoints de la API

Ver documentación completa en [GUIA_INTEGRACION_API_AWS.md](GUIA_INTEGRACION_API_AWS.md)

### **Autenticación**
- `POST /api/auth/register` - Registrar usuario
- `POST /api/auth/login` - Iniciar sesión
- `POST /api/auth/logout` - Cerrar sesión

### **Productos**
- `GET /api/products` - Listar productos
- `POST /api/products/create` - Crear producto
- `GET /api/products/search?q=` - Buscar productos

### **Carrito**
- `GET /api/cart` - Obtener carrito
- `POST /api/cart/add` - Agregar al carrito
- `DELETE /api/cart/remove/:itemId` - Eliminar del carrito

### **Órdenes**
- `GET /api/orders/user` - Mis órdenes
- `POST /api/orders/create` - Crear orden

---

## 🧪 Testing

### **Ejecutar tests**
```bash
flutter test
```

### **Probar API con Postman**
1. Importar colección de endpoints
2. Configurar variable `baseUrl`
3. Probar cada endpoint

---

## 🚧 Roadmap

### **Completado** ✅
- [x] Diseño de UI completo
- [x] State management con Provider
- [x] Modelos con serialización JSON
- [x] Repositorios para API
- [x] Servicio HTTP centralizado
- [x] Documentación completa

### **Pendiente** 🔄
- [ ] Implementar backend en AWS
- [ ] Conectar controllers con repositorios
- [ ] Testing unitario completo
- [ ] Testing de integración
- [ ] CI/CD con GitHub Actions
- [ ] Deploy en Google Play / App Store

---

## 👥 Contribuir

1. Fork el proyecto
2. Crear rama feature (`git checkout -b feature/NuevaCaracteristica`)
3. Commit cambios (`git commit -m 'Agregar nueva característica'`)
4. Push a la rama (`git push origin feature/NuevaCaracteristica`)
5. Abrir Pull Request

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver [LICENSE](LICENSE) para más detalles.

---

## 📞 Contacto

**UTLVTE Commerce Team**
- Email: soporte@utlvte.edu.ec
- Website: [utlvte.edu.ec](https://utlvte.edu.ec)

---

## 🙏 Agradecimientos

- Universidad Técnica Luis Vargas Torres de Esmeraldas
- Comunidad UTLVTE
- Flutter Community

---

**Última actualización:** 23 de Octubre, 2025  
**Versión:** 1.0.0  
**Estado:** ✅ Frontend completo | 🔄 Backend en progreso
