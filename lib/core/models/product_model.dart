class ProductModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final int? categoryId;
  final String status;
  final List<String> images;
  final int vendorId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isNew;
  final bool isBestSelling;
  final bool isDealOffer;
  final double? originalPrice;
  final double? discountPercentage;
  final DateTime? discountStartDate;
  final DateTime? discountEndDate;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    this.categoryId,
    required this.status,
    required this.images,
    required this.vendorId,
    required this.createdAt,
    required this.updatedAt,
    this.isNew = false,
    this.isBestSelling = false,
    this.isDealOffer = false,
    this.originalPrice,
    this.discountPercentage,
    this.discountStartDate,
    this.discountEndDate,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['product_id'] ?? json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: _parsePrice(json['price']),
      stock: json['stock'] ?? 0,
      category: json['category'] ?? '',
      categoryId: json['category_id'],
      status: json['status'] ?? 'active',
      images: json['image_url'] != null ? [json['image_url']] : [],
      vendorId: json['vendor_id'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      isNew: json['is_new'] == 1 || json['is_new'] == true,
      isBestSelling: json['is_best_selling'] == 1 || json['is_best_selling'] == true,
      isDealOffer: json['is_deal_offer'] == 1 || json['is_deal_offer'] == true,
      originalPrice: _parsePrice(json['original_price']),
      discountPercentage: _parsePrice(json['discount_percentage']),
      discountStartDate: json['discount_start_date'] != null ? DateTime.tryParse(json['discount_start_date']) : null,
      discountEndDate: json['discount_end_date'] != null ? DateTime.tryParse(json['discount_end_date']) : null,
    );
  }

  // Helper method to safely parse price from various formats
  static double _parsePrice(dynamic price) {
    if (price == null) return 0.0;
    
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) {
      try {
        return double.parse(price);
      } catch (e) {
                return 0.0;
      }
    }
    
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    final data = {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category_id': categoryId,
      'vendor_id': vendorId,
      'created_at': createdAt.toIso8601String(),
      'is_new': isNew ? 1 : 0,
      'is_best_selling': isBestSelling ? 1 : 0,
      'is_deal_offer': isDealOffer ? 1 : 0,
      'original_price': originalPrice,
      'discount_percentage': discountPercentage,
      'discount_start_date': discountStartDate?.toIso8601String(),
      'discount_end_date': discountEndDate?.toIso8601String(),
    };
    
    // Only include product_id if it's not 0 (indicating a new product)
    if (id != 0) {
      data['product_id'] = id;
    }
    
    return data;
  }

  bool get isActive => status == 'active';
  bool get isOutOfStock => stock <= 0;

  ProductModel copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    int? categoryId,
    String? status,
    List<String>? images,
    int? vendorId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isNew,
    bool? isBestSelling,
    bool? isDealOffer,
    double? originalPrice,
    double? discountPercentage,
    DateTime? discountStartDate,
    DateTime? discountEndDate,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      images: images ?? this.images,
      vendorId: vendorId ?? this.vendorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isNew: isNew ?? this.isNew,
      isBestSelling: isBestSelling ?? this.isBestSelling,
      isDealOffer: isDealOffer ?? this.isDealOffer,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      discountStartDate: discountStartDate ?? this.discountStartDate,
      discountEndDate: discountEndDate ?? this.discountEndDate,
    );
  }
} 