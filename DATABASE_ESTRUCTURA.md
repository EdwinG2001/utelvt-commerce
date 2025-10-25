# 🗄️ Estructura de Base de Datos para API AWS

## 📋 Tablas Recomendadas (MySQL/PostgreSQL)

### **1. Tabla: users**
```sql
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    profile_image VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Validación de email institucional
    CONSTRAINT chk_email CHECK (email LIKE '%@utlvte.edu.ec'),
    
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
);
```

### **2. Tabla: products**
```sql
CREATE TABLE products (
    id VARCHAR(36) PRIMARY KEY,
    seller_id VARCHAR(36) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    tag VARCHAR(20) NOT NULL, -- 'Nuevo', 'Usado'
    image_url VARCHAR(500),
    is_used BOOLEAN DEFAULT FALSE,
    estado VARCHAR(50), -- 'Excelente', 'Bueno', 'Regular'
    extras TEXT,
    is_servicio BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (seller_id) REFERENCES users(id) ON DELETE CASCADE,
    
    INDEX idx_seller (seller_id),
    INDEX idx_category (category),
    INDEX idx_tag (tag),
    INDEX idx_is_active (is_active),
    INDEX idx_created_at (created_at)
);
```

### **3. Tabla: cart_items**
```sql
CREATE TABLE cart_items (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    product_id VARCHAR(36) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    
    -- Un usuario no puede tener el mismo producto duplicado en el carrito
    UNIQUE KEY unique_user_product (user_id, product_id),
    
    INDEX idx_user (user_id),
    INDEX idx_product (product_id)
);
```

### **4. Tabla: orders**
```sql
CREATE TABLE orders (
    id VARCHAR(36) PRIMARY KEY,
    order_number VARCHAR(50) UNIQUE NOT NULL, -- ORD-2025-001
    user_id VARCHAR(36) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    tax DECIMAL(10, 2) DEFAULT 0.00,
    shipping DECIMAL(10, 2) DEFAULT 0.00,
    total DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'paid', 'processing', 'shipped', 'completed', 'cancelled') DEFAULT 'pending',
    notes TEXT,
    shipping_address TEXT,
    payment_method VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    INDEX idx_user (user_id),
    INDEX idx_status (status),
    INDEX idx_order_number (order_number),
    INDEX idx_created_at (created_at)
);
```

### **5. Tabla: order_items**
```sql
CREATE TABLE order_items (
    id VARCHAR(36) PRIMARY KEY,
    order_id VARCHAR(36) NOT NULL,
    product_id VARCHAR(36) NOT NULL,
    product_title VARCHAR(200) NOT NULL, -- Snapshot del título
    product_image VARCHAR(500), -- Snapshot de la imagen
    product_price DECIMAL(10, 2) NOT NULL, -- Snapshot del precio
    quantity INT NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL, -- product_price * quantity
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    
    INDEX idx_order (order_id),
    INDEX idx_product (product_id)
);
```

### **6. Tabla: favorites**
```sql
CREATE TABLE favorites (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    product_id VARCHAR(36) NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    
    -- Un usuario no puede tener el mismo producto duplicado en favoritos
    UNIQUE KEY unique_user_product (user_id, product_id),
    
    INDEX idx_user (user_id),
    INDEX idx_product (product_id)
);
```

### **7. Tabla: password_resets (Opcional)**
```sql
CREATE TABLE password_resets (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    token VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    INDEX idx_token (token),
    INDEX idx_user (user_id)
);
```

### **8. Tabla: sessions (Opcional - para manejo de tokens)**
```sql
CREATE TABLE sessions (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    token VARCHAR(500) NOT NULL,
    device_info VARCHAR(255),
    ip_address VARCHAR(45),
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    INDEX idx_user (user_id),
    INDEX idx_token (token),
    INDEX idx_expires_at (expires_at)
);
```

---

## 🔧 Procedimientos Almacenados Recomendados

### **1. Crear Usuario**
```sql
DELIMITER //

CREATE PROCEDURE sp_create_user(
    IN p_email VARCHAR(255),
    IN p_password_hash VARCHAR(255),
    IN p_first_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    IN p_phone VARCHAR(20)
)
BEGIN
    DECLARE v_user_id VARCHAR(36);
    
    -- Validar email institucional
    IF p_email NOT LIKE '%@utlvte.edu.ec' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Email debe ser institucional @utlvte.edu.ec';
    END IF;
    
    -- Verificar si email ya existe
    IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'El email ya está registrado';
    END IF;
    
    -- Generar UUID
    SET v_user_id = UUID();
    
    -- Insertar usuario
    INSERT INTO users (id, email, password_hash, first_name, last_name, phone)
    VALUES (v_user_id, p_email, p_password_hash, p_first_name, p_last_name, p_phone);
    
    -- Retornar usuario creado
    SELECT id, email, first_name, last_name, phone, profile_image, 
           created_at, is_verified
    FROM users 
    WHERE id = v_user_id;
END //

DELIMITER ;
```

### **2. Agregar al Carrito**
```sql
DELIMITER //

CREATE PROCEDURE sp_add_to_cart(
    IN p_user_id VARCHAR(36),
    IN p_product_id VARCHAR(36),
    IN p_quantity INT
)
BEGIN
    DECLARE v_cart_item_id VARCHAR(36);
    
    -- Verificar que el producto existe y está activo
    IF NOT EXISTS (SELECT 1 FROM products WHERE id = p_product_id AND is_active = TRUE) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Producto no disponible';
    END IF;
    
    -- Si ya existe, actualizar cantidad
    IF EXISTS (SELECT 1 FROM cart_items WHERE user_id = p_user_id AND product_id = p_product_id) THEN
        UPDATE cart_items 
        SET quantity = quantity + p_quantity
        WHERE user_id = p_user_id AND product_id = p_product_id;
        
        SELECT id FROM cart_items 
        WHERE user_id = p_user_id AND product_id = p_product_id
        INTO v_cart_item_id;
    ELSE
        -- Insertar nuevo item
        SET v_cart_item_id = UUID();
        
        INSERT INTO cart_items (id, user_id, product_id, quantity)
        VALUES (v_cart_item_id, p_user_id, p_product_id, p_quantity);
    END IF;
    
    -- Retornar item del carrito con datos del producto
    SELECT ci.id, ci.product_id, p.title as product_title, 
           p.image_url as product_image, p.price as product_price, 
           ci.quantity, ci.added_at
    FROM cart_items ci
    INNER JOIN products p ON ci.product_id = p.id
    WHERE ci.id = v_cart_item_id;
END //

DELIMITER ;
```

### **3. Crear Orden desde Carrito**
```sql
DELIMITER //

CREATE PROCEDURE sp_create_order_from_cart(
    IN p_user_id VARCHAR(36),
    IN p_notes TEXT,
    IN p_shipping_address TEXT,
    IN p_payment_method VARCHAR(50)
)
BEGIN
    DECLARE v_order_id VARCHAR(36);
    DECLARE v_order_number VARCHAR(50);
    DECLARE v_subtotal DECIMAL(10, 2);
    DECLARE v_total DECIMAL(10, 2);
    DECLARE v_year INT;
    DECLARE v_order_count INT;
    
    -- Verificar que el carrito no esté vacío
    IF NOT EXISTS (SELECT 1 FROM cart_items WHERE user_id = p_user_id) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'El carrito está vacío';
    END IF;
    
    -- Calcular subtotal
    SELECT SUM(p.price * ci.quantity)
    INTO v_subtotal
    FROM cart_items ci
    INNER JOIN products p ON ci.product_id = p.id
    WHERE ci.user_id = p_user_id;
    
    -- Calcular total (sin tax ni shipping por ahora)
    SET v_total = v_subtotal;
    
    -- Generar número de orden (ORD-2025-001)
    SET v_year = YEAR(CURDATE());
    SELECT COUNT(*) + 1 INTO v_order_count 
    FROM orders 
    WHERE YEAR(created_at) = v_year;
    
    SET v_order_number = CONCAT('ORD-', v_year, '-', LPAD(v_order_count, 3, '0'));
    
    -- Crear orden
    SET v_order_id = UUID();
    
    INSERT INTO orders (id, order_number, user_id, subtotal, tax, shipping, total, notes, shipping_address, payment_method)
    VALUES (v_order_id, v_order_number, p_user_id, v_subtotal, 0.00, 0.00, v_total, p_notes, p_shipping_address, p_payment_method);
    
    -- Copiar items del carrito a order_items
    INSERT INTO order_items (id, order_id, product_id, product_title, product_image, product_price, quantity, subtotal)
    SELECT UUID(), v_order_id, ci.product_id, p.title, p.image_url, p.price, ci.quantity, (p.price * ci.quantity)
    FROM cart_items ci
    INNER JOIN products p ON ci.product_id = p.id
    WHERE ci.user_id = p_user_id;
    
    -- Vaciar carrito
    DELETE FROM cart_items WHERE user_id = p_user_id;
    
    -- Retornar orden creada
    SELECT o.*, 
           (SELECT JSON_ARRAYAGG(
               JSON_OBJECT(
                   'productId', oi.product_id,
                   'productTitle', oi.product_title,
                   'productImage', oi.product_image,
                   'productPrice', oi.product_price,
                   'quantity', oi.quantity
               )
           ) FROM order_items oi WHERE oi.order_id = o.id) as items
    FROM orders o
    WHERE o.id = v_order_id;
END //

DELIMITER ;
```

### **4. Obtener Productos con Filtros**
```sql
DELIMITER //

CREATE PROCEDURE sp_get_products(
    IN p_category VARCHAR(50),
    IN p_search_query VARCHAR(255),
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT p.*, 
           CONCAT(u.first_name, ' ', u.last_name) as seller_name,
           u.email as seller_email
    FROM products p
    INNER JOIN users u ON p.seller_id = u.id
    WHERE p.is_active = TRUE
      AND (p_category IS NULL OR p.category = p_category)
      AND (p_search_query IS NULL OR 
           p.title LIKE CONCAT('%', p_search_query, '%') OR 
           p.description LIKE CONCAT('%', p_search_query, '%'))
    ORDER BY p.created_at DESC
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;
```

---

## 🔐 Índices Adicionales para Optimización

```sql
-- Búsqueda full-text en productos
CREATE FULLTEXT INDEX idx_product_search ON products(title, description);

-- Índice compuesto para búsquedas comunes
CREATE INDEX idx_products_active_category ON products(is_active, category, created_at);

-- Índice para órdenes por usuario y estado
CREATE INDEX idx_orders_user_status ON orders(user_id, status, created_at);
```

---

## 📊 Vistas Útiles

### **Vista: Productos con Información del Vendedor**
```sql
CREATE VIEW v_products_with_seller AS
SELECT 
    p.id, p.title, p.description, p.price, p.category, p.tag,
    p.image_url, p.is_used, p.estado, p.extras, p.is_servicio,
    p.created_at,
    u.id as seller_id,
    CONCAT(u.first_name, ' ', u.last_name) as seller_name,
    u.email as seller_email,
    u.phone as seller_phone
FROM products p
INNER JOIN users u ON p.seller_id = u.id
WHERE p.is_active = TRUE;
```

### **Vista: Resumen de Carrito por Usuario**
```sql
CREATE VIEW v_cart_summary AS
SELECT 
    ci.user_id,
    COUNT(ci.id) as item_count,
    SUM(p.price * ci.quantity) as total
FROM cart_items ci
INNER JOIN products p ON ci.product_id = p.id
GROUP BY ci.user_id;
```

---

## 🧪 Datos de Prueba

```sql
-- Insertar usuario de prueba
INSERT INTO users (id, email, password_hash, first_name, last_name, phone, is_verified)
VALUES 
('user-001', 'edwin.demo@utlvte.edu.ec', '$2b$10$...', 'Edwin', 'Demo', '0987654321', TRUE);

-- Insertar productos de prueba
INSERT INTO products (id, seller_id, title, description, price, category, tag, image_url, is_used, estado, is_servicio)
VALUES 
('prod-001', 'user-001', 'Laptop HP Core i5', '8GB RAM, 256GB SSD', 450.00, 'Tecnología', 'Usado', 'https://...', TRUE, 'Excelente', FALSE),
('prod-002', 'user-001', 'iPhone 13 Pro', 'Como nuevo, 128GB', 850.00, 'Tecnología', 'Usado', 'https://...', TRUE, 'Excelente', FALSE);
```

---

## ✅ Checklist Backend

- [ ] Crear base de datos
- [ ] Ejecutar script de tablas
- [ ] Crear procedimientos almacenados
- [ ] Implementar endpoints en Node.js/PHP/Python
- [ ] Configurar autenticación JWT
- [ ] Implementar bcrypt para passwords
- [ ] Configurar CORS para Flutter
- [ ] Probar endpoints con Postman
- [ ] Implementar rate limiting
- [ ] Configurar logs de errores
- [ ] Preparar servidor AWS (EC2/Lambda)
- [ ] Configurar S3 para imágenes
- [ ] Configurar dominio y SSL

---

¡Base de datos lista para tu API! 🚀
