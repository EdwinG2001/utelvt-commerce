import '../services/api_service.dart';
import '../config/api_config.dart';
import '../services/debug_service.dart';

/// Repositorio para gestionar favoritos mediante la API
class FavoritesRepository {
  /// Obtener IDs de productos favoritos del usuario
  Future<List<String>> getFavoriteIds() async {
    try {
      DebugService.info('Obteniendo favoritos', tag: 'FAVORITES_REPO');
      
      final response = await ApiService.get(
        ApiConfig.favorites,
        requiresAuth: true,
      );
      
      final favorites = (response['favorites'] as List)
          .map((id) => id.toString())
          .toList();
      
      DebugService.info('Favoritos obtenidos: ${favorites.length}', tag: 'FAVORITES_REPO');
      return favorites;
    } catch (e) {
      DebugService.error('Error al obtener favoritos: $e', tag: 'FAVORITES_REPO');
      rethrow;
    }
  }
  
  /// Agregar producto a favoritos
  Future<void> addFavorite(String productId) async {
    try {
      DebugService.info('Agregando a favoritos: $productId', tag: 'FAVORITES_REPO');
      
      await ApiService.post(
        ApiConfig.addFavorite,
        body: {'productId': productId},
        requiresAuth: true,
      );
      
      DebugService.info('Producto agregado a favoritos', tag: 'FAVORITES_REPO');
    } catch (e) {
      DebugService.error('Error al agregar favorito: $e', tag: 'FAVORITES_REPO');
      rethrow;
    }
  }
  
  /// Eliminar producto de favoritos
  Future<void> removeFavorite(String productId) async {
    try {
      DebugService.info('Eliminando de favoritos: $productId', tag: 'FAVORITES_REPO');
      
      await ApiService.delete(
        '${ApiConfig.removeFavorite}/$productId',
        requiresAuth: true,
      );
      
      DebugService.info('Producto eliminado de favoritos', tag: 'FAVORITES_REPO');
    } catch (e) {
      DebugService.error('Error al eliminar favorito: $e', tag: 'FAVORITES_REPO');
      rethrow;
    }
  }
  
  /// Alternar favorito (agregar si no existe, eliminar si existe)
  Future<bool> toggleFavorite(String productId) async {
    try {
      DebugService.info('Alternando favorito: $productId', tag: 'FAVORITES_REPO');
      
      final response = await ApiService.post(
        '${ApiConfig.favorites}/toggle',
        body: {'productId': productId},
        requiresAuth: true,
      );
      
      final isFavorite = response['isFavorite'] as bool;
      
      DebugService.info('Favorito alternado: $isFavorite', tag: 'FAVORITES_REPO');
      return isFavorite;
    } catch (e) {
      DebugService.error('Error al alternar favorito: $e', tag: 'FAVORITES_REPO');
      rethrow;
    }
  }
}
