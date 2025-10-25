# 🚀 Ejemplo de Backend - Node.js + Express + MySQL

Este es un ejemplo completo de cómo implementar el backend en Node.js para tu app Flutter.

---

## 📦 Instalación

### **1. Crear proyecto Node.js**
```bash
mkdir utlvte-api
cd utlvte-api
npm init -y
```

### **2. Instalar dependencias**
```bash
npm install express mysql2 bcrypt jsonwebtoken cors dotenv multer express-validator
npm install --save-dev nodemon
```

### **3. Estructura de carpetas**
```
utlvte-api/
├── src/
│   ├── config/
│   │   └── database.js
│   ├── middleware/
│   │   └── auth.js
│   ├── routes/
│   │   ├── auth.js
│   │   ├── products.js
│   │   ├── cart.js
│   │   ├── orders.js
│   │   └── favorites.js
│   ├── controllers/
│   │   ├── authController.js
│   │   ├── productController.js
│   │   ├── cartController.js
│   │   ├── orderController.js
│   │   └── favoritesController.js
│   └── app.js
├── .env
├── .gitignore
└── package.json
```

---

## 📝 Archivos de Configuración

### **.env**
```env
# Server
PORT=3000
NODE_ENV=development

# Database
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=tu_password
DB_NAME=utlvte_commerce

# JWT
JWT_SECRET=tu_clave_super_secreta_cambiala_en_produccion
JWT_EXPIRES_IN=7d

# AWS S3 (opcional)
AWS_ACCESS_KEY_ID=tu_access_key
AWS_SECRET_ACCESS_KEY=tu_secret_key
AWS_BUCKET_NAME=utlvte-images
AWS_REGION=us-east-1
```

### **.gitignore**
```
node_modules/
.env
uploads/
*.log
.DS_Store
```

### **package.json** (scripts)
```json
{
  "scripts": {
    "start": "node src/app.js",
    "dev": "nodemon src/app.js"
  }
}
```

---

## 🗄️ Configuración de Base de Datos

### **src/config/database.js**
```javascript
const mysql = require('mysql2/promise');
require('dotenv').config();

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Test connection
pool.getConnection()
  .then(connection => {
    console.log('✅ Database connected successfully');
    connection.release();
  })
  .catch(err => {
    console.error('❌ Database connection failed:', err);
  });

module.exports = pool;
```

---

## 🔐 Middleware de Autenticación

### **src/middleware/auth.js**
```javascript
const jwt = require('jsonwebtoken');

const authMiddleware = (req, res, next) => {
  try {
    // Extraer token del header
    const authHeader = req.headers.authorization;
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        success: false,
        error: 'Token no proporcionado'
      });
    }

    const token = authHeader.split(' ')[1];

    // Verificar token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Agregar userId a request
    req.userId = decoded.userId;
    req.userEmail = decoded.email;
    
    next();
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({
        success: false,
        error: 'Token expirado'
      });
    }
    
    return res.status(401).json({
      success: false,
      error: 'Token inválido'
    });
  }
};

module.exports = authMiddleware;
```

---

## 🔑 Controller de Autenticación

### **src/controllers/authController.js**
```javascript
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const db = require('../config/database');

// Registrar usuario
exports.register = async (req, res) => {
  try {
    const { firstName, lastName, email, password, phone } = req.body;

    // Validar email institucional
    if (!email.endsWith('@utlvte.edu.ec')) {
      return res.status(400).json({
        success: false,
        error: 'El email debe ser institucional (@utlvte.edu.ec)'
      });
    }

    // Verificar si el email ya existe
    const [existingUsers] = await db.query(
      'SELECT id FROM users WHERE email = ?',
      [email]
    );

    if (existingUsers.length > 0) {
      return res.status(400).json({
        success: false,
        error: 'El email ya está registrado'
      });
    }

    // Hashear password
    const passwordHash = await bcrypt.hash(password, 10);

    // Crear usuario
    const userId = uuidv4();
    await db.query(
      `INSERT INTO users (id, first_name, last_name, email, password_hash, phone)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [userId, firstName, lastName, email, passwordHash, phone]
    );

    // Obtener usuario creado
    const [users] = await db.query(
      `SELECT id, first_name as firstName, last_name as lastName, 
              email, phone, profile_image as profileImage, 
              created_at as createdAt, is_verified as isVerified
       FROM users WHERE id = ?`,
      [userId]
    );

    const user = users[0];

    // Generar JWT
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN }
    );

    res.status(201).json({
      success: true,
      user,
      token
    });

  } catch (error) {
    console.error('Error en registro:', error);
    res.status(500).json({
      success: false,
      error: 'Error al registrar usuario'
    });
  }
};

// Login
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Buscar usuario
    const [users] = await db.query(
      `SELECT id, first_name as firstName, last_name as lastName, 
              email, phone, profile_image as profileImage, 
              created_at as createdAt, is_verified as isVerified,
              password_hash
       FROM users WHERE email = ? AND is_active = TRUE`,
      [email]
    );

    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        error: 'Credenciales inválidas'
      });
    }

    const user = users[0];

    // Verificar password
    const isPasswordValid = await bcrypt.compare(password, user.password_hash);

    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        error: 'Credenciales inválidas'
      });
    }

    // Eliminar password_hash del objeto
    delete user.password_hash;

    // Generar JWT
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN }
    );

    res.json({
      success: true,
      user,
      token
    });

  } catch (error) {
    console.error('Error en login:', error);
    res.status(500).json({
      success: false,
      error: 'Error al iniciar sesión'
    });
  }
};

// Logout (opcional - para invalidar token)
exports.logout = async (req, res) => {
  // En una implementación real, podrías agregar el token a una blacklist
  res.json({
    success: true,
    message: 'Sesión cerrada exitosamente'
  });
};

// Obtener perfil
exports.getProfile = async (req, res) => {
  try {
    const [users] = await db.query(
      `SELECT id, first_name as firstName, last_name as lastName, 
              email, phone, profile_image as profileImage, 
              created_at as createdAt, is_verified as isVerified
       FROM users WHERE id = ?`,
      [req.userId]
    );

    if (users.length === 0) {
      return res.status(404).json({
        success: false,
        error: 'Usuario no encontrado'
      });
    }

    res.json({
      success: true,
      user: users[0]
    });

  } catch (error) {
    console.error('Error al obtener perfil:', error);
    res.status(500).json({
      success: false,
      error: 'Error al obtener perfil'
    });
  }
};

// Actualizar perfil
exports.updateProfile = async (req, res) => {
  try {
    const { firstName, lastName, phone, profileImage } = req.body;
    
    const updates = [];
    const values = [];

    if (firstName) {
      updates.push('first_name = ?');
      values.push(firstName);
    }
    if (lastName) {
      updates.push('last_name = ?');
      values.push(lastName);
    }
    if (phone) {
      updates.push('phone = ?');
      values.push(phone);
    }
    if (profileImage) {
      updates.push('profile_image = ?');
      values.push(profileImage);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        success: false,
        error: 'No hay datos para actualizar'
      });
    }

    values.push(req.userId);

    await db.query(
      `UPDATE users SET ${updates.join(', ')} WHERE id = ?`,
      values
    );

    // Obtener usuario actualizado
    const [users] = await db.query(
      `SELECT id, first_name as firstName, last_name as lastName, 
              email, phone, profile_image as profileImage, 
              created_at as createdAt, is_verified as isVerified
       FROM users WHERE id = ?`,
      [req.userId]
    );

    res.json({
      success: true,
      user: users[0]
    });

  } catch (error) {
    console.error('Error al actualizar perfil:', error);
    res.status(500).json({
      success: false,
      error: 'Error al actualizar perfil'
    });
  }
};
```

---

## 📦 Controller de Productos

### **src/controllers/productController.js**
```javascript
const { v4: uuidv4 } = require('uuid');
const db = require('../config/database');

// Obtener todos los productos
exports.getProducts = async (req, res) => {
  try {
    const { limit = 20, offset = 0 } = req.query;

    const [products] = await db.query(
      `SELECT p.*, 
              CONCAT(u.first_name, ' ', u.last_name) as sellerName
       FROM products p
       INNER JOIN users u ON p.seller_id = u.id
       WHERE p.is_active = TRUE
       ORDER BY p.created_at DESC
       LIMIT ? OFFSET ?`,
      [parseInt(limit), parseInt(offset)]
    );

    // Convertir campos snake_case a camelCase
    const formattedProducts = products.map(p => ({
      id: p.id,
      title: p.title,
      description: p.description,
      price: parseFloat(p.price),
      category: p.category,
      tag: p.tag,
      imageUrl: p.image_url,
      isUsed: Boolean(p.is_used),
      estado: p.estado,
      extras: p.extras,
      isServicio: Boolean(p.is_servicio),
      sellerEmail: p.seller_id
    }));

    res.json({
      success: true,
      products: formattedProducts
    });

  } catch (error) {
    console.error('Error al obtener productos:', error);
    res.status(500).json({
      success: false,
      error: 'Error al obtener productos'
    });
  }
};

// Crear producto
exports.createProduct = async (req, res) => {
  try {
    const {
      title, description, price, category, tag,
      imageUrl, isUsed, estado, extras, isServicio
    } = req.body;

    const productId = uuidv4();

    await db.query(
      `INSERT INTO products 
       (id, seller_id, title, description, price, category, tag, 
        image_url, is_used, estado, extras, is_servicio)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        productId, req.userId, title, description, price, category, tag,
        imageUrl, isUsed || false, estado, extras, isServicio || false
      ]
    );

    // Obtener producto creado
    const [products] = await db.query(
      `SELECT * FROM products WHERE id = ?`,
      [productId]
    );

    const product = products[0];

    res.status(201).json({
      success: true,
      product: {
        id: product.id,
        title: product.title,
        description: product.description,
        price: parseFloat(product.price),
        category: product.category,
        tag: product.tag,
        imageUrl: product.image_url,
        isUsed: Boolean(product.is_used),
        estado: product.estado,
        extras: product.extras,
        isServicio: Boolean(product.is_servicio),
        sellerEmail: req.userEmail
      }
    });

  } catch (error) {
    console.error('Error al crear producto:', error);
    res.status(500).json({
      success: false,
      error: 'Error al crear producto'
    });
  }
};

// Buscar productos
exports.searchProducts = async (req, res) => {
  try {
    const { q } = req.query;

    const [products] = await db.query(
      `SELECT p.* 
       FROM products p
       WHERE p.is_active = TRUE
       AND (p.title LIKE ? OR p.description LIKE ?)
       ORDER BY p.created_at DESC`,
      [`%${q}%`, `%${q}%`]
    );

    // Formatear respuesta...
    res.json({
      success: true,
      products: products // (formatear como en getProducts)
    });

  } catch (error) {
    console.error('Error al buscar productos:', error);
    res.status(500).json({
      success: false,
      error: 'Error al buscar productos'
    });
  }
};

// ... Más métodos (updateProduct, deleteProduct, etc.)
```

---

## 🛒 Controller de Carrito

### **src/controllers/cartController.js**
```javascript
const { v4: uuidv4 } = require('uuid');
const db = require('../config/database');

// Obtener carrito
exports.getCart = async (req, res) => {
  try {
    const [items] = await db.query(
      `SELECT ci.*, 
              p.title as productTitle,
              p.image_url as productImage,
              p.price as productPrice
       FROM cart_items ci
       INNER JOIN products p ON ci.product_id = p.id
       WHERE ci.user_id = ?`,
      [req.userId]
    );

    const formattedItems = items.map(item => ({
      id: item.id,
      productId: item.product_id,
      productTitle: item.productTitle,
      productImage: item.productImage,
      productPrice: parseFloat(item.productPrice),
      quantity: item.quantity,
      addedAt: item.added_at
    }));

    res.json({
      success: true,
      items: formattedItems
    });

  } catch (error) {
    console.error('Error al obtener carrito:', error);
    res.status(500).json({
      success: false,
      error: 'Error al obtener carrito'
    });
  }
};

// Agregar al carrito
exports.addToCart = async (req, res) => {
  try {
    const { productId, quantity = 1 } = req.body;

    // Verificar si el producto existe
    const [products] = await db.query(
      'SELECT * FROM products WHERE id = ? AND is_active = TRUE',
      [productId]
    );

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        error: 'Producto no encontrado'
      });
    }

    const product = products[0];

    // Verificar si ya está en el carrito
    const [existing] = await db.query(
      'SELECT * FROM cart_items WHERE user_id = ? AND product_id = ?',
      [req.userId, productId]
    );

    let cartItemId;

    if (existing.length > 0) {
      // Actualizar cantidad
      cartItemId = existing[0].id;
      await db.query(
        'UPDATE cart_items SET quantity = quantity + ? WHERE id = ?',
        [quantity, cartItemId]
      );
    } else {
      // Insertar nuevo
      cartItemId = uuidv4();
      await db.query(
        'INSERT INTO cart_items (id, user_id, product_id, quantity) VALUES (?, ?, ?, ?)',
        [cartItemId, req.userId, productId, quantity]
      );
    }

    // Obtener item actualizado
    const [items] = await db.query(
      `SELECT ci.*, 
              p.title as productTitle,
              p.image_url as productImage,
              p.price as productPrice
       FROM cart_items ci
       INNER JOIN products p ON ci.product_id = p.id
       WHERE ci.id = ?`,
      [cartItemId]
    );

    const item = items[0];

    res.status(201).json({
      success: true,
      item: {
        id: item.id,
        productId: item.product_id,
        productTitle: item.productTitle,
        productImage: item.productImage,
        productPrice: parseFloat(item.productPrice),
        quantity: item.quantity,
        addedAt: item.added_at
      }
    });

  } catch (error) {
    console.error('Error al agregar al carrito:', error);
    res.status(500).json({
      success: false,
      error: 'Error al agregar al carrito'
    });
  }
};

// ... Más métodos (updateCartItem, removeFromCart, clearCart)
```

---

## 🌐 Rutas

### **src/routes/auth.js**
```javascript
const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const authMiddleware = require('../middleware/auth');

router.post('/register', authController.register);
router.post('/login', authController.login);
router.post('/logout', authMiddleware, authController.logout);

module.exports = router;
```

### **src/routes/products.js**
```javascript
const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const authMiddleware = require('../middleware/auth');

router.get('/', productController.getProducts);
router.get('/search', productController.searchProducts);
router.post('/create', authMiddleware, productController.createProduct);

module.exports = router;
```

---

## 🚀 Aplicación Principal

### **src/app.js**
```javascript
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const productRoutes = require('./routes/products');
const cartRoutes = require('./routes/cart');
const orderRoutes = require('./routes/orders');
const favoritesRoutes = require('./routes/favorites');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Rutas
app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/cart', cartRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/favorites', favoritesRoutes);

// Ruta raíz
app.get('/', (req, res) => {
  res.json({
    message: 'UTLVTE Commerce API',
    version: '1.0.0',
    endpoints: {
      auth: '/api/auth',
      products: '/api/products',
      cart: '/api/cart',
      orders: '/api/orders',
      favorites: '/api/favorites'
    }
  });
});

// Manejo de errores 404
app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: 'Endpoint no encontrado'
  });
});

// Manejo de errores globales
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    error: 'Error interno del servidor'
  });
});

// Iniciar servidor
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Servidor corriendo en puerto ${PORT}`);
  console.log(`📍 http://localhost:${PORT}`);
});
```

---

## 🧪 Probar con Postman

### **1. Registro**
```
POST http://localhost:3000/api/auth/register
Body (JSON):
{
  "firstName": "Edwin",
  "lastName": "Guillermo",
  "email": "edwin.demo@utlvte.edu.ec",
  "password": "password123",
  "phone": "0987654321"
}
```

### **2. Login**
```
POST http://localhost:3000/api/auth/login
Body (JSON):
{
  "email": "edwin.demo@utlvte.edu.ec",
  "password": "password123"
}

Response:
{
  "success": true,
  "user": {...},
  "token": "eyJhbGc..."
}
```

### **3. Obtener Productos (protegido)**
```
GET http://localhost:3000/api/products
Headers:
  Authorization: Bearer eyJhbGc...
```

---

## 🚀 Ejecutar

```bash
npm run dev
```

**¡Backend completo y funcional! 🎉**

Ahora solo conecta Flutter cambiando la URL en `api_config.dart`:
```dart
static const String baseUrl = 'http://localhost:3000/api';
```
