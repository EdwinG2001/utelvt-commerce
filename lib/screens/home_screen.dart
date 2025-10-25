import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/colors.dart';
import '../widgets/product_card.dart';
import '../widgets/app_drawer.dart';
import '../controllers/product_controller.dart';
import '../controllers/user_data_manager.dart';
import '../controllers/cart_controller.dart';
import 'cart_screen.dart';
import 'publish_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'categories_screen.dart';
import '../services/debug_breakpoints.dart';
import '../services/debug_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    DebugBreakpoints.widgetLifecycle('HomeScreen', 'initState');
  }

  @override
  void dispose() {
    DebugBreakpoints.widgetLifecycle('HomeScreen', 'dispose');
    _searchController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    DebugBreakpoints.widgetLifecycle('HomeScreen', 'build');
    return Consumer3<ProductController, UserDataManager, CartController>(
      builder:
          (context, productController, userDataManager, cartController, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.background,
          drawer: const AppDrawer(),
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
            leading: Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu,
                    color: Theme.of(context).colorScheme.onSurface),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
              ],
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.shopping_cart_outlined,
                        color: Theme.of(context).colorScheme.onSurface),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CartScreen()),
                      );
                    },
                  ),
                  if (cartController.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: UTLVTEColors.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            cartController.itemCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.surface,
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    productController.updateSearchQuery(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar productos...',
                    hintStyle: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.5)),
                    prefixIcon: Icon(Icons.search,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7)),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.7)),
                            onPressed: () {
                              _searchController.clear();
                              productController.updateSearchQuery('');
                            },
                          )
                        : IconButton(
                            icon: Icon(Icons.tune,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.7)),
                            onPressed: () => _showAdvancedFilters(
                                context, productController),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.outline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.outline),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: UTLVTEColors.primaryGreen),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                ),
              ),

              // Filters removed: categories and inline price filter.
              // Categories will be handled via the bottom navigation 'Categorías' button.

              // Banner "Somos UTELVT"
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                height: 120, // Altura del banner
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/somos_utelvt.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      // Widget de respaldo si la imagen no se encuentra
                      return Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [UTLVTEColors.primaryGreen, UTLVTEColors.red],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'SOMOS UTELVT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Products Grid
              Expanded(
                child: productController.filteredProducts.isEmpty
                    ? _buildEmptyProducts()
                    : Padding(
                        padding: const EdgeInsets.all(16),
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio:
                                0.68, // 🔧 AJUSTA ESTE VALOR: más bajo = más alto cada producto (0.6-0.8 recomendado)
                            crossAxisSpacing:
                                12, // Más espacio horizontal entre productos
                            mainAxisSpacing:
                                12, // Más espacio vertical entre productos
                          ),
                          itemCount: productController.filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product =
                                productController.filteredProducts[index];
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
                                        content: Text(
                                            '${product.title} eliminado del carrito'),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                  } else {
                                    // Breakpoint 1: Antes de agregar al carrito
                                    DebugBreakpoints.beforeAddToCart(
                                        product, context);

                                    cartController.addToCart(product);

                                    // Breakpoint 2: Después de agregar al carrito
                                    DebugBreakpoints.afterAddToCart(
                                        product, cartController.itemCount);

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            '${product.title} agregado al carrito'),
                                        backgroundColor:
                                            UTLVTEColors.primaryGreen,
                                      ),
                                    );
                                  }
                                } catch (error, stackTrace) {
                                  DebugBreakpoints.onError(error, stackTrace,
                                      'HomeScreen.onAddToCart');
                                  DebugService.error(
                                      'Error al agregar producto al carrito: $error',
                                      tag: 'HOME');
                                }
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PublishScreen()),
              );
            },
            backgroundColor: UTLVTEColors.primaryGreen,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            selectedItemColor: UTLVTEColors.primaryGreen,
            unselectedItemColor: Colors.grey,
            currentIndex: 0,
            selectedFontSize: 11,
            unselectedFontSize: 10,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Inicio',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: 'Categorías',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag_outlined),
                label: 'Compras',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Perfil',
              ),
            ],
            onTap: (index) {
              switch (index) {
                case 0:
                  // Already on home
                  break;
                case 1:
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CategoriesScreen()),
                  );
                  break;
                case 2:
                  // Open Orders screen (Historial de compras)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const OrdersScreen()),
                  );
                  break;
                case 3:
                  // Open Profile screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ProfileScreen()),
                  );
                  break;
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyProducts() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No se encontraron productos',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Intenta con otros términos de búsqueda o categorías',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              context.read<ProductController>().clearFilters();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: UTLVTEColors.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text(
              'Limpiar filtros',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showAdvancedFilters(
      BuildContext context, ProductController productController) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Consumer<ProductController>(
        builder: (context, controller, child) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      'Filtros Avanzados',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close,
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                  ],
                ),
              ),

              // Filter content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price Range
                      Text(
                        'Rango de Precio',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPriceRangeFilter(controller),

                      const SizedBox(height: 24),

                      // Categories
                      Text(
                        'Categorías',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildCategoriesFilter(controller),
                    ],
                  ),
              ),
            ),

              // Apply and Clear buttons
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Clear button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          _minPriceController.clear();
                          _maxPriceController.clear();
                          productController.clearAllFilters();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Filtros limpiados'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: UTLVTEColors.primaryGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Limpiar',
                          style: TextStyle(
                            color: UTLVTEColors.primaryGreen,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Apply button
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Filtros aplicados'),
                              backgroundColor: UTLVTEColors.primaryGreen,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UTLVTEColors.primaryGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Aplicar Filtros',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        ),
      ),
    );
  }  Widget _buildPriceRangeFilter(ProductController productController) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _minPriceController,
                decoration: InputDecoration(
                  labelText: 'Precio mínimo',
                  labelStyle:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: UTLVTEColors.primaryGreen),
                  ),
                  prefixText: '\$',
                  prefixStyle:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  suffixIcon: _minPriceController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _minPriceController.clear();
                            productController.updateMinPrice('');
                          },
                        )
                      : null,
                ),
                style:
                    TextStyle(color: Theme.of(context).colorScheme.onSurface),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  productController.updateMinPrice(value);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _maxPriceController,
                decoration: InputDecoration(
                  labelText: 'Precio máximo',
                  labelStyle:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: UTLVTEColors.primaryGreen),
                  ),
                  prefixText: '\$',
                  prefixStyle:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  suffixIcon: _maxPriceController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _maxPriceController.clear();
                            productController.updateMaxPrice('');
                          },
                        )
                      : null,
                ),
                style:
                    TextStyle(color: Theme.of(context).colorScheme.onSurface),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  productController.updateMaxPrice(value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Botón para limpiar solo filtros de precio
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              _minPriceController.clear();
              _maxPriceController.clear();
              productController.clearPriceFilters();
            },
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Limpiar precios'),
            style: TextButton.styleFrom(
              foregroundColor: UTLVTEColors.primaryGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesFilter(ProductController productController) {
    final categories = ['Todo'] + productController.getCategories().where((cat) => cat != 'Todo').toList();
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = productController.selectedCategory == category;
        return FilterChip(
          label: Text(category),
          selected: isSelected,
          onSelected: (selected) {
            productController.updateSelectedCategory(selected ? category : 'Todo');
          },
          selectedColor: UTLVTEColors.primaryGreen.withOpacity(0.2),
          checkmarkColor: UTLVTEColors.primaryGreen,
          backgroundColor: category == 'Todo' 
              ? UTLVTEColors.red.withOpacity(0.1) 
              : null,
          labelStyle: TextStyle(
            color: category == 'Todo' && isSelected 
                ? UTLVTEColors.red 
                : isSelected 
                    ? UTLVTEColors.primaryGreen 
                    : Theme.of(context).colorScheme.onSurface,
            fontWeight: category == 'Todo' ? FontWeight.bold : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }
}
