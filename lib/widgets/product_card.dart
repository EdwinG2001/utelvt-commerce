import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../theme/colors.dart';
import '../controllers/favorites_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/user_data_manager.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatefulWidget {
  final String title;
  final String description;
  final double price;
  final String tag;
  final String? productId;
  final String? imageUrl;
  final String? category;
  final VoidCallback? onAddToCart;
  final VoidCallback? onContact;
  final bool showFavoriteButton;

  const ProductCard({
    super.key,
    required this.title,
    required this.description,
    required this.price,
    required this.tag,
    this.productId,
    this.imageUrl,
    this.category,
    this.onAddToCart,
    this.onContact,
    this.showFavoriteButton = true,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  @override
  Widget build(BuildContext context) {
    return Consumer3<FavoritesController, UserDataManager, CartController>(
      builder: (context, favoritesController, userDataManager, cartController,
          child) {
        final isFavorite = widget.productId != null &&
            favoritesController.isFavorite(widget.productId!);
        // Escuchar directamente al CartController para re-render inmediato
        final isInCart = widget.productId != null &&
            cartController.isInCart(widget.productId!);

        return GestureDetector(
          onTap: () => _navigateToProductDetail(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Image
                    Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: UTLVTEColors.lightGreen.withOpacity(0.3),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: _buildProductImage(),
                      ),
                    ),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Title
                            Text(
                              widget.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 2),

                            // Description
                            Expanded(
                              child: Text(
                                widget.description,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withOpacity(0.7),
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Price and Tag Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '\$${widget.price.toStringAsFixed(0)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: UTLVTEColors.primaryGreen,
                                      ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: UTLVTEColors.primaryGreen,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    widget.tag,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 10,
                                        ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            // Action buttons
                            Row(
                              children: widget.onContact != null
                                  ? [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            if (widget.onAddToCart != null) {
                                              widget.onAddToCart!();
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            curve: Curves.easeOut,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            decoration: BoxDecoration(
                                              color: isInCart
                                                  ? UTLVTEColors.primaryGreen
                                                  : Colors.transparent,
                                              border: Border.all(
                                                  color: UTLVTEColors
                                                      .primaryGreen),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.shopping_cart,
                                                    size: 12,
                                                    color: isInCart
                                                        ? Colors.white
                                                        : UTLVTEColors
                                                            .primaryGreen),
                                                const SizedBox(width: 4),
                                                AnimatedSwitcher(
                                                  duration: const Duration(
                                                      milliseconds: 150),
                                                  transitionBuilder:
                                                      (child, anim) =>
                                                          FadeTransition(
                                                              opacity: anim,
                                                              child: child),
                                                  child: Text(
                                                    isInCart
                                                        ? 'Agregado'
                                                        : 'Agregar',
                                                    key: ValueKey<bool>(
                                                        isInCart),
                                                    style: TextStyle(
                                                        color: isInCart
                                                            ? Colors.white
                                                            : UTLVTEColors
                                                                .primaryGreen,
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: widget.onContact ??
                                              () => _showContactDialog(context),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            decoration: BoxDecoration(
                                              color: UTLVTEColors.primaryGreen,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(Icons.message,
                                                    size: 12,
                                                    color: Colors.white),
                                                const SizedBox(width: 4),
                                                const Text('Contact',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ]
                                  : [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            if (widget.onAddToCart != null) {
                                              widget.onAddToCart!();
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            curve: Curves.easeOut,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            decoration: BoxDecoration(
                                              color: isInCart
                                                  ? UTLVTEColors.primaryGreen
                                                  : Colors.transparent,
                                              border: Border.all(
                                                  color: UTLVTEColors
                                                      .primaryGreen),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.shopping_cart,
                                                    size: 12,
                                                    color: isInCart
                                                        ? Colors.white
                                                        : UTLVTEColors
                                                            .primaryGreen),
                                                const SizedBox(width: 4),
                                                AnimatedSwitcher(
                                                  duration: const Duration(
                                                      milliseconds: 150),
                                                  transitionBuilder:
                                                      (child, anim) =>
                                                          FadeTransition(
                                                              opacity: anim,
                                                              child: child),
                                                  child: Text(
                                                    isInCart
                                                        ? 'Agregado'
                                                        : 'Agregar',
                                                    key: ValueKey<bool>(
                                                        isInCart),
                                                    style: TextStyle(
                                                        color: isInCart
                                                            ? Colors.white
                                                            : UTLVTEColors
                                                                .primaryGreen,
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Favorite button
                if (widget.showFavoriteButton && widget.productId != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        // Crear un producto temporal para agregar a favoritos
                        // En una implementación real, esto vendría del ProductController
                        final product = Product(
                          id: widget.productId!,
                          title: widget.title,
                          description: widget.description,
                          price: widget.price,
                          category: 'Varios', // Categoría por defecto
                          tag: widget.tag,
                          imageUrl: '',
                          estado: 'No especificado',
                          isServicio: false,
                        );

                        favoritesController.toggleFavorite(product);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isFavorite
                              ? Colors.red
                              : Theme.of(context).colorScheme.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              spreadRadius: 1,
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite
                              ? Colors.white
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.7),
                          size: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToProductDetail(BuildContext context) {
    if (widget.productId != null) {
      // Crear un producto temporal para la navegación
      final product = Product(
        id: widget.productId!,
        title: widget.title,
        description: widget.description,
        price: widget.price,
        category: widget.category ?? 'Varios',
        tag: widget.tag,
        imageUrl: widget.imageUrl ?? '',
        estado: 'No especificado',
        isServicio: false,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetailScreen(product: product),
        ),
      );
    }
  }

  Widget _buildProductImage() {
    // Si hay una imagen URL válida, mostrarla
    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      // Verificar si es una ruta de archivo local
      if (widget.imageUrl!.startsWith('/') || widget.imageUrl!.contains('\\')) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            child: Image.file(
              File(widget.imageUrl!),
              fit: BoxFit
                  .contain, // Cambiado de cover a contain para mostrar la imagen completa
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholderImage();
              },
            ),
          ),
        );
      }
      // Si es una URL de red (para futuras implementaciones)
      else if (widget.imageUrl!.startsWith('http')) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            child: Image.network(
              widget.imageUrl!,
              fit: BoxFit
                  .contain, // Cambiado de cover a contain para mostrar la imagen completa
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: UTLVTEColors.lightGreen.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          UTLVTEColors.primaryGreen),
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholderImage();
              },
            ),
          ),
        );
      }
    }

    // Placeholder por defecto
    return _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            UTLVTEColors.lightGreen.withOpacity(0.3),
            UTLVTEColors.primaryGreen.withOpacity(0.1),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_outlined,
              color: UTLVTEColors.primaryGreen.withOpacity(0.6),
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              'Sin imagen',
              style: TextStyle(
                color: UTLVTEColors.primaryGreen.withOpacity(0.7),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de contacto próximamente disponible'),
        backgroundColor: UTLVTEColors.primaryGreen,
      ),
    );
  }
}
