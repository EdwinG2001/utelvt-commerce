import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/colors.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';
import '../controllers/user_data_manager.dart';
import '../controllers/cart_controller.dart';
import '../services/debug_breakpoints.dart';
import '../services/debug_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _selectedCategory;
  late final ProductController _productController;

  @override
  void initState() {
    super.initState();
    _productController = Provider.of<ProductController>(context, listen: false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _productController.updateCategoryScreenFilter('', notify: false);
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: UTLVTEColors.primaryGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.school,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.auto_awesome,
              color: UTLVTEColors.primaryGreen,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              'UTELVT IA COMMERCE',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      body: Consumer2<ProductController, UserDataManager>(
        builder: (context, productController, userDataManager, child) {
          // Usar el CartController global provisto por Provider para unificar instancia con Home
          final cartController = Provider.of<CartController>(context);
          final categories = productController.getCategories();

          return Column(
            children: [
              // Categories Header
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Categorías',
                      style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: UTLVTEColors.primaryGreen,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explora productos por categoría',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.7),
                          ),
                    ),
                  ],
                ),
              ),

              // Categories Grid
              Container(
                height: 100,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = _selectedCategory == category;

                    return GestureDetector(
                      onTap: () {
                        final newCategory = isSelected ? 'Todo' : category;
                        _selectedCategory = isSelected ? null : category;
                        // Primero actualizamos el estado local
                        setState(() {});
                        // Luego actualizamos el controlador
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          productController
                              .updateCategoryScreenFilter(newCategory);
                        });
                      },
                      child: Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? UTLVTEColors.primaryGreen
                              : Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : Theme.of(context)
                                    .colorScheme
                                    .outline
                                    .withOpacity(0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context)
                                  .colorScheme
                                  .shadow
                                  .withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getCategoryIcon(category),
                              size: 32,
                              color: isSelected
                                  ? Colors.white
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              category,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Products Section
              Expanded(
                child: _buildProductsGrid(productController, cartController),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductsGrid(
      ProductController productController, cartController) {
    final categoryProducts = productController.getCategoryScreenProducts();

    if (categoryProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'No hay productos en esta categoría',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Intenta con otra categoría',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68, // 🔧 AJUSTA ESTE VALOR: más bajo = más alto cada producto (0.6-0.8 recomendado)
          crossAxisSpacing: 12, // Más espacio horizontal entre productos
          mainAxisSpacing: 12, // Más espacio vertical entre productos
        ),
        itemCount: categoryProducts.length,
        itemBuilder: (context, index) {
          final product = categoryProducts[index];
          return ProductCard(
            title: product.title,
            description: product.description,
            price: product.price,
            tag: product.tag,
            productId: product.id,
            imageUrl: product.imageUrl,
            category: product.category,
            onAddToCart: () {
              try {
                // Toggle: si está en el carrito, lo quitamos; si no está, lo agregamos
                if (cartController.isInCart(product.id)) {
                  cartController.removeFromCart(product.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.title} eliminado del carrito'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                } else {
                  // Breakpoint 1: Antes de agregar al carrito
                  DebugBreakpoints.beforeAddToCart(product, context);

                  cartController.addToCart(product);

                  // Breakpoint 2: Después de agregar al carrito
                  DebugBreakpoints.afterAddToCart(
                      product, cartController.itemCount);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.title} agregado al carrito'),
                      backgroundColor: UTLVTEColors.primaryGreen,
                    ),
                  );
                }
              } catch (error, stackTrace) {
                DebugBreakpoints.onError(
                    error, stackTrace, 'CategoriesScreen.onAddToCart');
                DebugService.error(
                    'Error al agregar producto al carrito: $error',
                    tag: 'CATEGORIES');
              }
            },
          );
        },
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Moda y accesorios':
        return Icons.shopping_bag;
      case 'Tecnología y electrónica':
        return Icons.laptop;
      case 'Alimentos y bebidas':
        return Icons.local_dining;
      case 'Varios':
        return Icons.category;
      default:
        return Icons.shopping_cart;
    }
  }
}
