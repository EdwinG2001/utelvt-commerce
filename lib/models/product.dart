class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String tag;
  final String imageUrl;
  final bool isUsed;
  final String estado;
  final String? extras;
  final bool isServicio; // true para servicio, false para producto
  final String? sellerEmail; // Email del vendedor

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.tag,
    required this.imageUrl,
    required this.estado,
    this.extras,
    required this.isServicio,
    this.isUsed = false,
    this.sellerEmail,
  });
  
  /// Convertir a JSON para enviar a la API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'tag': tag,
      'imageUrl': imageUrl,
      'isUsed': isUsed,
      'estado': estado,
      'extras': extras,
      'isServicio': isServicio,
      'sellerEmail': sellerEmail,
    };
  }
  
  /// Crear desde JSON recibido de la API
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      tag: json['tag'] as String,
      imageUrl: json['imageUrl'] as String,
      isUsed: json['isUsed'] as bool? ?? false,
      estado: json['estado'] as String,
      extras: json['extras'] as String?,
      isServicio: json['isServicio'] as bool,
      sellerEmail: json['sellerEmail'] as String?,
    );
  }
}
