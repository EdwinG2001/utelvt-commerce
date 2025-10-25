import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductController extends ChangeNotifier {
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = '';
  String _selectedCategory = 'Todo';
  String _selectedPriceRange = 'Todos';
  String _selectedTag = 'Todos';
  String _categoryScreenFilter = '';
  bool _isLoading = false;
  double? _minPrice;
  double? _maxPrice;

  List<Product> get allProducts => _allProducts;
  List<Product> get filteredProducts => _filteredProducts;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedPriceRange => _selectedPriceRange;
  String get selectedTag => _selectedTag;
  String get categoryScreenFilter => _categoryScreenFilter;
  bool get isLoading => _isLoading;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;

  // Obtener productos filtrados específicamente para la pantalla de categorías
  List<Product> getCategoryScreenProducts() {
    if (_categoryScreenFilter.isEmpty || _categoryScreenFilter == 'Todo') {
      return _allProducts;
    }
    return _allProducts
        .where((product) => product.category == _categoryScreenFilter)
        .toList();
  }

  void updateCategoryScreenFilter(String category, {bool notify = true}) {
    _categoryScreenFilter = category;
    if (notify) {
      notifyListeners();
    }
  }

  ProductController() {
    _initializeProducts();
  }

  void _initializeProducts() {
    _allProducts = [
      Product(
        id: '1',
        title: 'Laptop HP Pavilion',
        description:
            'Laptop HP Pavilion 15.6", Intel Core i5, 8GB RAM, 512GB SSD, Windows 11',
        price: 800,
        category: 'Tecnología',
        tag: 'Usado',
        imageUrl: '',
        estado: 'Buen estado',
        isServicio: false,
        sellerEmail: 'juan.perez@utlvte.edu.ec',
      ),
      Product(
        id: '2',
        title: 'Guitarra Acústica Yamaha C40',
        description:
            'Guitarra acústica Yamaha C40, con funda incluida. Perfecta para principiantes',
        price: 150,
        category: 'Música',
        tag: 'Nuevo',
        imageUrl: '',
        estado: 'Nuevo',
        isServicio: false,
        sellerEmail: 'ana.lopez@utlvte.edu.ec',
        extras: 'Incluye funda',
      ),
      Product(
        id: '3',
        title: 'Clases de Matemáticas - Nivel Universitario',
        description:
            'Clases particulares de matemáticas. Nivel universitario. Modalidad presencial o virtual',
        price: 15,
        category: 'Servicios',
        tag: 'Servicio',
        imageUrl: '',
        estado: 'Disponible',
        isServicio: true,
        sellerEmail: 'carlos.mendez@utlvte.edu.ec',
        extras: 'Grupos reducidos, material digital',
      ),
      Product(
        id: '4',
        title: 'iPhone 12 Pro Max',
        description: '128GB, color azul, con cargador original.',
        price: 450,
        category: 'Tecnología y electrónica',
        tag: 'Usado',
        imageUrl: '',
        estado: 'Usado - Excelente',
        extras: 'Incluye caja original y accesorios',
        isServicio: false,
        isUsed: true,
        sellerEmail: 'juan.perez@utlvte.edu.ec',
      ),
      Product(
        id: '5',
        title: 'Café Premium Colombiano',
        description: '500g, tostado artesanal, recién molido.',
        price: 12,
        category: 'Alimentos y bebidas',
        tag: 'Nuevo',
        imageUrl: '',
        estado: 'Nuevo',
        extras: 'Empaque al vacío, tostado reciente',
        isServicio: false,
        sellerEmail: 'carlos.mendez@utlvte.edu.ec',
      ),
      Product(
        id: '6',
        title: 'Reloj Casio G-Shock',
        description: 'Resistente al agua, cronómetro, muy bueno.',
        price: 35,
        category: 'Moda y accesorios',
        tag: 'Usado',
        imageUrl: '',
        estado: 'Usado - Buen estado',
        extras: 'Incluye manual y estuche original',
        isServicio: false,
        isUsed: true,
        sellerEmail: 'ana.lopez@utlvte.edu.ec',
      ),
      Product(
        id: '7',
        title: 'Laptop Dell Inspiron',
        description: 'i5, 8GB RAM, 256GB SSD, ideal para estudio.',
        price: 320,
        category: 'Tecnología y electrónica',
        tag: 'Usado',
        imageUrl: '',
        estado: 'Usado - Muy buen estado',
        extras: 'Batería nueva, Windows 11 Pro activado',
        isServicio: false,
        isUsed: true,
        sellerEmail: 'juan.perez@utlvte.edu.ec',
      ),
    ];
    _applyFilters(); // Aplicar filtros iniciales en lugar de asignación directa
    notifyListeners();
  }

  void addProduct(Product product) {
    _allProducts.insert(0, product); // Agregar al inicio
    _applyFilters();
    notifyListeners();
  }

  void updateProduct(Product updatedProduct) {
    final index = _allProducts.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _allProducts[index] = updatedProduct;
      _applyFilters();
      notifyListeners();
    }
  }

  void removeProduct(String productId) {
    _allProducts.removeWhere((product) => product.id == productId);
    _applyFilters();
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void updateSelectedCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void updateSelectedPriceRange(String priceRange) {
    _selectedPriceRange = priceRange;
    _applyFilters();
    notifyListeners();
  }

  void updateMinPrice(String value) {
    if (value.isEmpty) {
      _minPrice = null;
    } else {
      _minPrice = double.tryParse(value);
    }
    _applyFilters();
    notifyListeners();
  }

  void updateMaxPrice(String value) {
    if (value.isEmpty) {
      _maxPrice = null;
    } else {
      _maxPrice = double.tryParse(value);
    }
    _applyFilters();
    notifyListeners();
  }

  void updateSelectedTag(String tag) {
    _selectedTag = tag;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredProducts = _allProducts.where((product) {
      // Filtro por categoría
      bool categoryMatch =
          _selectedCategory == 'Todo' || product.category == _selectedCategory;

      // Filtro por búsqueda
      bool searchMatch = _searchQuery.isEmpty ||
          product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          product.category.toLowerCase().contains(_searchQuery.toLowerCase());

      // Filtro por rango de precio
      bool priceMatch = _selectedPriceRange == 'Todos' ||
          _isPriceInRange(product.price, _selectedPriceRange);

      // Filtro por precio personalizado (mínimo y máximo)
      bool customPriceMatch = true;
      if (_minPrice != null && product.price < _minPrice!) {
        customPriceMatch = false;
      }
      if (_maxPrice != null && product.price > _maxPrice!) {
        customPriceMatch = false;
      }

      // Filtro por etiqueta
      bool tagMatch = _selectedTag == 'Todos' || product.tag == _selectedTag;

      return categoryMatch &&
          searchMatch &&
          priceMatch &&
          customPriceMatch &&
          tagMatch;
    }).toList();
  }

  bool _isPriceInRange(double price, String range) {
    switch (range) {
      case 'Menos de \$10':
        return price < 10;
      case '\$10 - \$50':
        return price >= 10 && price <= 50;
      case '\$50 - \$100':
        return price >= 50 && price <= 100;
      case '\$100 - \$200':
        return price >= 100 && price <= 200;
      case 'Más de \$200':
        return price > 200;
      default:
        return true;
    }
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'Todo';
    _selectedPriceRange = 'Todos';
    _selectedTag = 'Todos';
    _minPrice = null;
    _maxPrice = null;
    _applyFilters();
    notifyListeners();
  }

  List<Product> getProductsByCategory(String category) {
    return _allProducts
        .where((product) => product.category == category)
        .toList();
  }

  List<String> getCategories() {
    return [
      'Todo',
      'Moda y accesorios',
      'Tecnología y electrónica',
      'Alimentos y bebidas',
      'Varios'
    ];
  }

  List<String> getPriceRanges() {
    return [
      'Todos',
      'Menos de \$10',
      '\$10 - \$50',
      '\$50 - \$100',
      '\$100 - \$200',
      'Más de \$200'
    ];
  }

  List<String> getTags() {
    final tags = _allProducts.map((p) => p.tag).toSet().toList();
    tags.insert(0, 'Todos');
    return tags;
  }

  int getProductCount() {
    return _allProducts.length;
  }

  int getFilteredProductCount() {
    return _filteredProducts.length;
  }

  // Resetear todos los filtros
  void clearAllFilters() {
    _searchQuery = '';
    _selectedCategory = 'Todo';
    _selectedPriceRange = 'Todos';
    _selectedTag = 'Todos';
    _minPrice = null;
    _maxPrice = null;
    _applyFilters();
    notifyListeners();
  }

  // Resetear solo filtros de precio
  void clearPriceFilters() {
    _minPrice = null;
    _maxPrice = null;
    _applyFilters();
    notifyListeners();
  }
}
