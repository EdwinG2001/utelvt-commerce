import '../models/product.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import '../services/debug_service.dart';

/// Repositorio para gestionar productos mediante la API
class ProductRepository {
  /// Obtener todos los productos
  Future<List<Product>> getProducts({
    int? limit,
    int? offset,
  }) async {
    try {
      DebugService.info('Obteniendo productos', tag: 'PRODUCT_REPO');
      
      final queryParams = <String, String>{};
      if (limit != null) queryParams['limit'] = limit.toString();
      if (offset != null) queryParams['offset'] = offset.toString();
      
      final response = await ApiService.get(
        ApiConfig.products,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      
      final productsData = response['products'] as List;
      final products = productsData
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Productos obtenidos: ${products.length}', tag: 'PRODUCT_REPO');
      return products;
    } catch (e) {
      DebugService.error('Error al obtener productos: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Obtener producto por ID
  Future<Product> getProductById(String productId) async {
    try {
      DebugService.info('Obteniendo producto: $productId', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.get(
        '${ApiConfig.productById}/$productId',
      );
      
      final productData = response['product'] as Map<String, dynamic>;
      final product = Product.fromJson(productData);
      
      DebugService.info('Producto obtenido exitosamente', tag: 'PRODUCT_REPO');
      return product;
    } catch (e) {
      DebugService.error('Error al obtener producto: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Buscar productos
  Future<List<Product>> searchProducts(String query) async {
    try {
      DebugService.info('Buscando productos: $query', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.get(
        ApiConfig.searchProducts,
        queryParameters: {'q': query},
      );
      
      final productsData = response['products'] as List;
      final products = productsData
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Resultados encontrados: ${products.length}', tag: 'PRODUCT_REPO');
      return products;
    } catch (e) {
      DebugService.error('Error al buscar productos: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Obtener productos por categoría
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      DebugService.info('Obteniendo productos de categoría: $category', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.get(
        '${ApiConfig.productsByCategory}/$category',
      );
      
      final productsData = response['products'] as List;
      final products = productsData
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Productos obtenidos: ${products.length}', tag: 'PRODUCT_REPO');
      return products;
    } catch (e) {
      DebugService.error('Error al obtener productos por categoría: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Crear nuevo producto
  Future<Product> createProduct(Product product) async {
    try {
      DebugService.info('Creando producto: ${product.title}', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.post(
        ApiConfig.createProduct,
        body: product.toJson(),
        requiresAuth: true,
      );
      
      final productData = response['product'] as Map<String, dynamic>;
      final newProduct = Product.fromJson(productData);
      
      DebugService.info('Producto creado exitosamente', tag: 'PRODUCT_REPO');
      return newProduct;
    } catch (e) {
      DebugService.error('Error al crear producto: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Actualizar producto existente
  Future<Product> updateProduct(String productId, Product product) async {
    try {
      DebugService.info('Actualizando producto: $productId', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.put(
        '${ApiConfig.updateProduct}/$productId',
        body: product.toJson(),
        requiresAuth: true,
      );
      
      final productData = response['product'] as Map<String, dynamic>;
      final updatedProduct = Product.fromJson(productData);
      
      DebugService.info('Producto actualizado exitosamente', tag: 'PRODUCT_REPO');
      return updatedProduct;
    } catch (e) {
      DebugService.error('Error al actualizar producto: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Eliminar producto
  Future<void> deleteProduct(String productId) async {
    try {
      DebugService.info('Eliminando producto: $productId', tag: 'PRODUCT_REPO');
      
      await ApiService.delete(
        '${ApiConfig.deleteProduct}/$productId',
        requiresAuth: true,
      );
      
      DebugService.info('Producto eliminado exitosamente', tag: 'PRODUCT_REPO');
    } catch (e) {
      DebugService.error('Error al eliminar producto: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Subir imagen de producto
  Future<String> uploadProductImage(String imagePath) async {
    try {
      DebugService.info('Subiendo imagen de producto', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.uploadImage(
        imagePath,
        fieldName: 'productImage',
      );
      
      final imageUrl = response['imageUrl'] as String;
      
      DebugService.info('Imagen subida exitosamente', tag: 'PRODUCT_REPO');
      return imageUrl;
    } catch (e) {
      DebugService.error('Error al subir imagen: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
  
  /// Obtener productos del usuario actual (mis publicaciones)
  Future<List<Product>> getUserProducts() async {
    try {
      DebugService.info('Obteniendo productos del usuario', tag: 'PRODUCT_REPO');
      
      final response = await ApiService.get(
        '${ApiConfig.products}/user',
        requiresAuth: true,
      );
      
      final productsData = response['products'] as List;
      final products = productsData
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      
      DebugService.info('Productos del usuario obtenidos: ${products.length}', tag: 'PRODUCT_REPO');
      return products;
    } catch (e) {
      DebugService.error('Error al obtener productos del usuario: $e', tag: 'PRODUCT_REPO');
      rethrow;
    }
  }
}
