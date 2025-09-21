class ProductMediaModel {
  final int? mediaId;
  final int? productId;
  final String url;
  final String type; // 'image' or 'video'
  final DateTime? createdAt;

  ProductMediaModel({
    this.mediaId,
    this.productId,
    required this.url,
    required this.type,
    this.createdAt,
  });

  factory ProductMediaModel.fromJson(Map<String, dynamic> json) {
    return ProductMediaModel(
      mediaId: json['media_id'],
      productId: json['product_id'],
      url: json['media_url'] ?? json['url'] ?? '',
      type: json['media_type'] ?? 'image',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'media_id': mediaId,
      'product_id': productId,
      'url': url,
      'type': type,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  ProductMediaModel copyWith({
    int? mediaId,
    int? productId,
    String? url,
    String? type,
    DateTime? createdAt,
  }) {
    return ProductMediaModel(
      mediaId: mediaId ?? this.mediaId,
      productId: productId ?? this.productId,
      url: url ?? this.url,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }
} 