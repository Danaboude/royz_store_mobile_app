class Product {
  final int productId;
  final String name;
  final String imageUrl;
  final String description;
  final int categoryId;
  final String categoryName;
  final String vendorName;
  final int stock;
  final double averageRating;
  final int reviewCount;
  final bool isNew;
  final bool isBestSelling;
  final bool isDealOffer;
  final double? originalPrice;
  final double? discountPercentage;
  final double finalPrice;
  final bool hasActiveDiscount;

  Product({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.vendorName,
    required this.stock,
    required this.averageRating,
    required this.reviewCount,
    required this.isNew,
    required this.isBestSelling,
    required this.isDealOffer,
    required this.originalPrice,
    required this.discountPercentage,
    required this.finalPrice,
    required this.hasActiveDiscount,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    productId: json['product_id'],
    name: json['name'] ?? '',
    imageUrl: json['image_url'] ?? '',
    description: json['description'] ?? '',
    categoryId: json['category_id'],
    categoryName: json['category_name'] ?? '',
    vendorName: json['vendor_name'] ?? '',
    stock: json['stock'] is int ? json['stock'] : int.tryParse(json['stock'].toString()) ?? 0,
    averageRating: double.tryParse(json['average_rating'].toString()) ?? 0.0,
    reviewCount: json['review_count'] is int ? json['review_count'] : int.tryParse(json['review_count'].toString()) ?? 0,
    isNew: json['is_new'] == true || json['is_new'] == 1,
    isBestSelling: json['is_best_selling'] == true || json['is_best_selling'] == 1,
    isDealOffer: json['is_deal_offer'] == true || json['is_deal_offer'] == 1,
    originalPrice: json['original_price'] != null ? double.tryParse(json['original_price'].toString()) : null,
    discountPercentage: json['discount_percentage'] != null ? double.tryParse(json['discount_percentage'].toString()) : null,
    finalPrice: double.tryParse(json['final_price'].toString()) ?? 0.0,
    hasActiveDiscount: json['has_active_discount'] == true || json['has_active_discount'] == 1,
  );
} 