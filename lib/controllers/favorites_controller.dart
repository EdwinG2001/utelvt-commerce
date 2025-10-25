import 'package:flutter/material.dart';
import '../models/product.dart';

class FavoritesController extends ChangeNotifier {
  List<Product> _favoriteProducts = [];
  bool _isLoading = false;

  List<Product> get favoriteProducts => _favoriteProducts;
  bool get isLoading => _isLoading;
  int get favoriteCount => _favoriteProducts.length;
  bool get isEmpty => _favoriteProducts.isEmpty;

  void addToFavorites(Product product) {
    if (!_favoriteProducts.any((p) => p.id == product.id)) {
      _favoriteProducts.add(product);
      notifyListeners();
    }
  }

  void removeFromFavorites(String productId) {
    _favoriteProducts.removeWhere((product) => product.id == productId);
    notifyListeners();
  }

  void toggleFavorite(Product product) {
    if (isFavorite(product.id)) {
      removeFromFavorites(product.id);
    } else {
      addToFavorites(product);
    }
  }

  bool isFavorite(String productId) {
    return _favoriteProducts.any((product) => product.id == productId);
  }

  void clearFavorites() {
    _favoriteProducts.clear();
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Filtrar favoritos por categoría
  List<Product> getFavoritesByCategory(String category) {
    if (category == 'Todo') {
      return _favoriteProducts;
    }
    return _favoriteProducts.where((product) => product.category == category).toList();
  }

  // Buscar en favoritos
  List<Product> searchFavorites(String query) {
    if (query.isEmpty) {
      return _favoriteProducts;
    }
    
    return _favoriteProducts.where((product) {
      return product.title.toLowerCase().contains(query.toLowerCase()) ||
             product.description.toLowerCase().contains(query.toLowerCase()) ||
             product.category.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Obtener categorías de favoritos
  List<String> getFavoriteCategories() {
    final categories = _favoriteProducts.map((product) => product.category).toSet().toList();
    categories.insert(0, 'Todo');
    return categories;
  }
}




