import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import '../theme/colors.dart';
import '../widgets/image_picker_widget.dart';
import '../controllers/product_controller.dart';
import '../controllers/user_data_manager.dart';
import '../models/product.dart';
import '../services/gemini_service.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController(); // Sin valor inicial
  final _descriptionController = TextEditingController();
  final _estadoController = TextEditingController();
  final _extrasController = TextEditingController();
  
  String? _selectedCategory;
  List<File> _selectedImages = [];
  bool _isServicio = false;
  bool _isProducto = false;
  
  final List<String> _categories = [
    'Moda y accesorios',
    'Tecnología y electrónica',
    'Alimentos y bebidas',
    'Varios',
  ];
  
  // Getter para saber si los campos deben estar habilitados
  bool get _canEnableFields {
    // Tanto servicios como productos requieren al menos una imagen
    if (_isServicio || _isProducto) return _selectedImages.isNotEmpty;
    // Si no se ha seleccionado nada, campos deshabilitados
    return false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _estadoController.dispose();
    _extrasController.dispose();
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
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () {
            Navigator.pop(context);
          },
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
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart_outlined, color: Theme.of(context).colorScheme.onSurface),
                onPressed: () {},
              ),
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
                  child: const Center(
                    child: Text(
                      '0',
                      style: TextStyle(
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Publicar anuncio',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Form Card
              Container(
                padding: const EdgeInsets.all(20),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info message
                    if (!_canEnableFields)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Sube una imagen y selecciona el tipo de publicación para habilitar los campos',
                                style: TextStyle(
                                  color: Colors.blue[900],
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Photos Section with Analyze Button
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ImagePickerWidget(
                          images: _selectedImages,
                          onImagesChanged: (images) {
                            setState(() {
                              _selectedImages = images;
                            });
                          },
                          maxImages: 5,
                        ),
                        // El botón de análisis se integra ahora en "Validar" más abajo.
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Type Selection
                    Text(
                      'Tipo:',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              // Servicio
                              Row(
                                children: [
                                  Radio<String>(
                                    value: 'servicio',
                                    groupValue: _isServicio ? 'servicio' : (_isProducto ? 'producto' : null),
                                    onChanged: _selectedImages.isEmpty 
                                      ? null 
                                      : (value) {
                                          setState(() {
                                            _isServicio = true;
                                            _isProducto = false;
                                          });
                                        },
                                    activeColor: UTLVTEColors.primaryGreen,
                                  ),
                                  Text(
                                    'Servicio',
                                    style: TextStyle(
                                      color: _selectedImages.isEmpty 
                                        ? Theme.of(context).colorScheme.onSurface.withOpacity(0.4)
                                        : Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              // Producto
                              Row(
                                children: [
                                  Radio<String>(
                                    value: 'producto',
                                    groupValue: _isServicio ? 'servicio' : (_isProducto ? 'producto' : null),
                                    onChanged: _selectedImages.isEmpty 
                                      ? null 
                                      : (value) {
                                          setState(() {
                                            _isProducto = true;
                                            _isServicio = false;
                                          });
                                        },
                                    activeColor: UTLVTEColors.primaryGreen,
                                  ),
                                  Text(
                                    'Producto',
                                    style: TextStyle(
                                      color: _selectedImages.isEmpty 
                                        ? Theme.of(context).colorScheme.onSurface.withOpacity(0.4)
                                        : Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            // Caso: ninguno seleccionado
                            if (!_isServicio && !_isProducto) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Selecciona Servicio o Producto primero'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            // Si es servicio, validar que tenga imagen
                            if (_isServicio) {
                              if (_selectedImages.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Sube una imagen antes de continuar'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Servicio seleccionado — completa los campos manualmente'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              return;
                            }

                            // Si es producto, validar que exista una imagen y luego analizar
                            if (_isProducto) {
                              if (_selectedImages.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Sube una imagen antes de validar'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              // Ejecutar análisis (muestra diálogo de carga y maneja errores internamente)
                              await _analyzeImage();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: UTLVTEColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.auto_awesome, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'Validar con IA',
                                style: TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Title Field
                    _buildTextField(
                      label: 'Título',
                      controller: _titleController,
                      enabled: _canEnableFields,
                      hintText: 'Ej. Calculadora Científica Casio',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El título es requerido';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Price Field (numeric only)
                    _buildTextField(
                      label: 'Precio (USD)',
                      controller: _priceController,
                      enabled: _canEnableFields,
                      hintText: '\$0.00',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El precio es requerido';
                        }
                        final price = double.tryParse(value);
                        if (price == null) {
                          return 'Ingresa un precio válido';
                        }
                        if (price <= 0) {
                          return 'El precio debe ser mayor a 0';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Estado Field
                    _buildTextField(
                      label: 'Estado',
                      controller: _estadoController,
                      enabled: _canEnableFields,
                      hintText: 'Ej. Nuevo, Usado, Como nuevo',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El estado es requerido';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Extras Field
                    _buildTextField(
                      label: 'Extras',
                      controller: _extrasController,
                      enabled: _canEnableFields,
                      hintText: 'Características adicionales',
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Category Dropdown (moved down)
                    _buildCategoryDropdown(),
                    
                    const SizedBox(height: 20),
                    
                    // Description Field
                    _buildTextField(
                      label: 'Descripción',
                      controller: _descriptionController,
                      enabled: _canEnableFields,
                      hintText: 'Detalles, estado, entrega, etc.',
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'La descripción es requerida';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _clearForm,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: UTLVTEColors.primaryGreen),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              'Limpiar',
                              style: TextStyle(color: UTLVTEColors.primaryGreen),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _publishAd,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: UTLVTEColors.primaryGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              'Publicar',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hintText,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: UTLVTEColors.primaryGreen),
            ),
            filled: true,
            fillColor: enabled 
              ? Theme.of(context).colorScheme.surface
              : Theme.of(context).colorScheme.surface.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categoría',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: InputDecoration(
            hintText: 'Selecciona...',
            hintStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: UTLVTEColors.primaryGreen),
            ),
            filled: true,
            fillColor: _canEnableFields
              ? Theme.of(context).colorScheme.surface
              : Theme.of(context).colorScheme.surface.withOpacity(0.5),
            suffixIcon: const Icon(Icons.keyboard_arrow_down),
          ),
          items: _categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: _canEnableFields
            ? (value) {
                setState(() {
                  _selectedCategory = value;
                });
              }
            : null,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Selecciona una categoría';
            }
            return null;
          },
        ),
      ],
    );
  }


  Future<void> _analyzeImage() async {
    if (_selectedImages.isEmpty || !_isProducto) return;

    try {
      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Analizar la imagen con Gemini
      final analysis = await GeminiService.analyzeProductImage(_selectedImages.first);

      // Cerrar el diálogo de carga
      Navigator.pop(context);

      // Actualizar los campos del formulario
      setState(() {
        _titleController.text = analysis.name;
        _descriptionController.text = analysis.description;
        _estadoController.text = analysis.condition;
        // Opcional: añadir el color a extras
        if (analysis.color.isNotEmpty) {
          _extrasController.text = 'Color: ${analysis.color}';
        }
      });

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Análisis completado! Los campos han sido actualizados.'),
          backgroundColor: UTLVTEColors.primaryGreen,
        ),
      );

    } catch (e) {
      // Cerrar el diálogo de carga si está abierto
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Mostrar diálogo con detalle del error y opción de copiar
      if (!context.mounted) return;
      final errorText = e.toString();
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error al analizar la imagen'),
          content: SingleChildScrollView(
            child: SelectableText(errorText),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: errorText));
                if (context.mounted) Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Error copiado al portapapeles')),
                );
              },
              child: const Text('Copiar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    }
  }

  void _clearForm() {
    if (!mounted) return;
    setState(() {
      _titleController.clear();
      _priceController.clear(); // Dejar vacío, no 0.00
      _descriptionController.clear();
      _estadoController.clear();
      _extrasController.clear();
      _selectedCategory = null;
      _selectedImages.clear();
      _isServicio = false;
      _isProducto = false;
    });
  }

  void _publishAd() {
    if (_formKey.currentState!.validate()) {
      // Crear nuevo producto
      final newProduct = Product(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        category: _selectedCategory!,
        tag: 'Nuevo',
        imageUrl: _selectedImages.isNotEmpty ? _selectedImages.first.path : '',
        estado: _estadoController.text,
        extras: _extrasController.text.isNotEmpty ? _extrasController.text : null,
        isServicio: _isServicio,
        isUsed: false,
      );
      
      // Agregar producto al controlador global
      context.read<ProductController>().addProduct(newProduct);
      
      // Agregar producto a los datos del usuario actual
      context.read<UserDataManager>().addUserProduct(newProduct);
      
      String message = 'Anuncio "${_titleController.text}" publicado exitosamente';
      if (_selectedImages.isNotEmpty) {
        message += ' con ${_selectedImages.length} imagen(es)';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: UTLVTEColors.primaryGreen,
          action: SnackBarAction(
            label: 'Ver productos',
            textColor: Colors.white,
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      );
      
      // Clear form after successful publish
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _clearForm();
        }
      });
    }
  }
}
