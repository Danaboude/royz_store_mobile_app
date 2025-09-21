

enum ProductStatus {
  active,
  inactive,
  draft,
  pending,
  rejected,
}

// Cache for product data to reduce backend calls
class ProductCache {
  static final Map<String, Product> _cache = {};
  static final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheExpiry = Duration(minutes: 5); // Cache for 5 minutes

  static void cacheProduct(Product product) {
    _cache[product.id] = product;
    _cacheTimestamps[product.id] = DateTime.now();
  }

  static Product? getCachedProduct(String id) {
    final timestamp = _cacheTimestamps[id];
    if (timestamp == null) return null;
    
    if (DateTime.now().difference(timestamp) > _cacheExpiry) {
      _cache.remove(id);
      _cacheTimestamps.remove(id);
      return null;
    }
    
    return _cache[id];
  }

  static void clearCache() {
    _cache.clear();
    _cacheTimestamps.clear();
  }

  static void removeFromCache(String id) {
    _cache.remove(id);
    _cacheTimestamps.remove(id);
  }
}

enum ProductCategory {
  electronics,
  clothing,
  home,
  beauty,
  sports,
  books,
  automotive,
  food,
  health,
  toys,
  other,
}

class Product {
  final String id;
  final String name;
  final String description;
  final String? shortDescription;
  final double price;
  final double? comparePrice;
  final int stockQuantity;
  final ProductStatus status;
  final ProductCategory category;
  final String? primaryImageUrl;
  final String? sku;
  final String? barcode;
  final double weight;
  final List<String> tags;
  final bool isNew;
  final bool isBestSelling;
  final bool isDealOffer;
  final double? rating;
  final int? reviewCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String vendorId;
  final int? viewCount;
  final int? soldCount;
  final int? categoryId;
  final double? discountPercentageValue;
  final DateTime? discountStartDate;
  final DateTime? discountEndDate;
  final bool isGift;
  final bool isDeleted;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    this.shortDescription,
    required this.price,
    this.comparePrice,
    required this.stockQuantity,
    required this.status,
    required this.category,
    this.primaryImageUrl,
    this.sku,
    this.barcode,
    required this.weight,
    required this.tags,
    this.isNew = false,
    this.isBestSelling = false,
    this.isDealOffer = false,
    this.rating,
    this.reviewCount,
    required this.createdAt,
    this.updatedAt,
    required this.vendorId,
    this.viewCount,
    this.soldCount,
    this.categoryId,
    this.discountPercentageValue,
    this.discountStartDate,
    this.discountEndDate,
    this.isGift = false,
    this.isDeleted = false,
  });



  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? shortDescription,
    double? price,
    double? comparePrice,
    int? stockQuantity,
    ProductStatus? status,
    ProductCategory? category,
    String? primaryImageUrl,
    String? sku,
    String? barcode,
    double? weight,
    List<String>? tags,
    bool? isNew,
    bool? isBestSelling,
    bool? isDealOffer,
    double? rating,
    int? reviewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? vendorId,
    int? viewCount,
    int? soldCount,
    int? categoryId,
    double? discountPercentageValue,
    DateTime? discountStartDate,
    DateTime? discountEndDate,
    bool? isGift,
    bool? isDeleted,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      price: price ?? this.price,
      comparePrice: comparePrice ?? this.comparePrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      status: status ?? this.status,
      category: category ?? this.category,
      primaryImageUrl: primaryImageUrl ?? this.primaryImageUrl,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      weight: weight ?? this.weight,
      tags: tags ?? this.tags,
      isNew: isNew ?? this.isNew,
      isBestSelling: isBestSelling ?? this.isBestSelling,
      isDealOffer: isDealOffer ?? this.isDealOffer,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      vendorId: vendorId ?? this.vendorId,
      viewCount: viewCount ?? this.viewCount,
      soldCount: soldCount ?? this.soldCount,
      categoryId: categoryId ?? this.categoryId,
      discountPercentageValue: discountPercentageValue ?? this.discountPercentageValue,
      discountStartDate: discountStartDate ?? this.discountStartDate,
      discountEndDate: discountEndDate ?? this.discountEndDate,
      isGift: isGift ?? this.isGift,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': id,
      'name': name,
      'description': description,
      'shortDescription': shortDescription,
      'price': price,
      'original_price': comparePrice,
      'stock': stockQuantity,
      'status': status.name,
      'category': category.name,
      'image_url': primaryImageUrl,
      'sku': sku,
      'barcode': barcode,
      'weight': weight,
      'tags': tags,
      'is_new': isNew,
      'is_best_selling': isBestSelling,
      'is_deal_offer': isDealOffer,
      'rating': rating,
      'reviewCount': reviewCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'vendor_id': vendorId,
      'viewCount': viewCount,
      'soldCount': soldCount,
      'category_id': categoryId,
      'discount_percentage': discountPercentageValue,
      'discount_start_date': discountStartDate?.toIso8601String(),
      'discount_end_date': discountEndDate?.toIso8601String(),
      'is_gift': isGift,
      'is_deleted': isDeleted,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double? safeToDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return null;
        }
      }
      return null;
    }

    // Helper function to safely convert to int
    int? safeToInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) {
        try {
          return int.parse(value);
        } catch (e) {
          return null;
        }
      }
      return null;
    }

    // Helper function to safely convert to bool
    bool safeToBool(dynamic value) {
      if (value == null) return false;
      if (value is bool) return value;
      if (value is int) return value != 0;
      if (value is String) {
        return value.toLowerCase() == 'true' || value == '1';
      }
      return false;
    }

    return Product(
      id: json['id']?.toString() ?? json['product_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      shortDescription: json['shortDescription']?.toString(),
      price: safeToDouble(json['price']) ?? 0.0,
      comparePrice: safeToDouble(json['comparePrice']) ?? safeToDouble(json['original_price']),
      stockQuantity: safeToInt(json['stockQuantity']) ?? safeToInt(json['stock']) ?? 0,
      status: ProductStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => ProductStatus.draft,
      ),
      category: ProductCategory.values.firstWhere(
        (category) => category.name == json['category'],
        orElse: () => ProductCategory.other,
      ),
      primaryImageUrl: json['primaryImageUrl']?.toString() ?? json['image_url']?.toString(),
      sku: json['sku']?.toString(),
      barcode: json['barcode']?.toString(),
      weight: safeToDouble(json['weight']) ?? 0.0,
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'] as List)
          : <String>[],
      isNew: safeToBool(json['isNew']) || safeToBool(json['is_new']),
      isBestSelling: safeToBool(json['isBestSelling']) || safeToBool(json['is_best_selling']),
      isDealOffer: safeToBool(json['isDealOffer']) || safeToBool(json['is_deal_offer']),
      rating: safeToDouble(json['rating']),
      reviewCount: safeToInt(json['reviewCount']),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String)
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
      vendorId: json['vendorId']?.toString() ?? json['vendor_id']?.toString() ?? '',
      viewCount: safeToInt(json['viewCount']),
      soldCount: safeToInt(json['soldCount']),
      categoryId: safeToInt(json['categoryId']) ?? safeToInt(json['category_id']),
      discountPercentageValue: safeToDouble(json['discountPercentage']) ?? safeToDouble(json['discount_percentage']),
      discountStartDate: json['discountStartDate'] != null 
          ? DateTime.parse(json['discountStartDate'] as String)
          : json['discount_start_date'] != null
              ? DateTime.parse(json['discount_start_date'] as String)
              : null,
      discountEndDate: json['discountEndDate'] != null 
          ? DateTime.parse(json['discountEndDate'] as String)
          : json['discount_end_date'] != null
              ? DateTime.parse(json['discount_end_date'] as String)
              : null,
      isGift: safeToBool(json['isGift']) || safeToBool(json['is_gift']),
      isDeleted: safeToBool(json['isDeleted']) || safeToBool(json['deleted']),
    );
  }

  // Helper methods
  bool get hasDiscount => comparePrice != null && comparePrice! > price;
  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((comparePrice! - price) / comparePrice!) * 100;
  }

  bool get isOutOfStock => stockQuantity <= 0;
  bool get isLowStock => stockQuantity > 0 && stockQuantity <= 10;

  // Cache this product
  void cache() {
    ProductCache.cacheProduct(this);
  }

  // Get cached product by ID
  static Product? getCached(String id) {
    return ProductCache.getCachedProduct(id);
  }

  // Clear all cache
  static void clearCache() {
    ProductCache.clearCache();
  }

  // Remove from cache
  static void removeFromCache(String id) {
    ProductCache.removeFromCache(id);
  }
} 