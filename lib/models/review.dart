class Review {
  final int id;
  final int productId;
  final String customerName;
  final String comment;
  final int rating;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.productId,
    required this.customerName,
    required this.comment,
    required this.rating,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'],
    productId: json['product_id'],
    customerName: json['customer_name'] ?? '',
    comment: json['comment'] ?? '',
    rating: json['rating'] ?? 0,
    createdAt: DateTime.parse(json['created_at']),
  );
} 