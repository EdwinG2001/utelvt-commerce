/// Modelo para representar items del carrito
class CartItem {
  final String id;
  final String productId;
  final String productTitle;
  final String productImage;
  final double productPrice;
  final int quantity;
  final DateTime addedAt;

  const CartItem({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.productImage,
    required this.productPrice,
    required this.quantity,
    required this.addedAt,
  });

  double get total => productPrice * quantity;

  CartItem copyWith({
    String? id,
    String? productId,
    String? productTitle,
    String? productImage,
    double? productPrice,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productImage: productImage ?? this.productImage,
      productPrice: productPrice ?? this.productPrice,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }
  
  /// Convertir a JSON para enviar a la API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productTitle': productTitle,
      'productImage': productImage,
      'productPrice': productPrice,
      'quantity': quantity,
      'addedAt': addedAt.toIso8601String(),
    };
  }
  
  /// Crear desde JSON recibido de la API
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productTitle: json['productTitle'] as String,
      productImage: json['productImage'] as String,
      productPrice: (json['productPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
      addedAt: DateTime.parse(json['addedAt'] as String),
    );
  }
}
