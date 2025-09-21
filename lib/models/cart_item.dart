class CartItem {
  final int id;
  final String name;
  final String imageUrl;
  final double price;
  int quantity;
  final double? originalPrice;
  final double? discountPercentage;
  final double totalPrice;
  final bool hasActiveDiscount;
  final int stock;

  CartItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    this.originalPrice,
    this.discountPercentage,
    required this.totalPrice,
    required this.hasActiveDiscount,
    required this.stock,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final hasDiscount = json['has_active_discount'] == true || json['has_active_discount'] == 1;
    final originalPrice = json['original_price'] != null ? double.tryParse(json['original_price'].toString()) : null;
    final discountPercentage = json['discount_percentage'] != null ? double.tryParse(json['discount_percentage'].toString()) : null;
    double price = double.tryParse(json['product_price'].toString()) ?? 0.0;
    if (hasDiscount && originalPrice != null && discountPercentage != null) {
      price = (originalPrice * (1 - discountPercentage / 100)).roundToDouble();
    }
    final stock = json['stock'] is int ? json['stock'] : int.tryParse(json['stock'].toString()) ?? 999999;
    return CartItem(
      id: json['product_id'] ?? json['id'],
      name: json['product_name'] ?? '',
      imageUrl: json['product_image'] ?? '',
      price: price,
      quantity: json['quantity'] ?? 1,
      originalPrice: originalPrice,
      discountPercentage: discountPercentage,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
      hasActiveDiscount: hasDiscount,
      stock: stock,
    );
  }
} 