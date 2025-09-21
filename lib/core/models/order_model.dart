class OrderModel {
  final int id;
  final String orderNumber;
  final int customerId;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final double totalAmount;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final List<OrderItemModel> items;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final String? deliveryNotes;
  final int? deliveryPersonnelId;
  final String? deliveryPersonnelName;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.items,
    required this.orderDate,
    this.deliveryDate,
    this.deliveryNotes,
    this.deliveryPersonnelId,
    this.deliveryPersonnelName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderNumber: json['order_number'] ?? '',
      customerId: json['customer_id'],
      customerName: json['customer_name'] ?? '',
      customerPhone: json['customer_phone'] ?? '',
      customerAddress: json['customer_address'] ?? '',
      totalAmount: _parseAmount(json['total_amount']),
      status: json['status'] ?? 'pending',
      paymentStatus: json['payment_status'] ?? 'pending',
      paymentMethod: json['payment_method'] ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => OrderItemModel.fromJson(item))
              .toList() ??
          [],
      orderDate: DateTime.parse(json['order_date']),
      deliveryDate: json['delivery_date'] != null
          ? DateTime.parse(json['delivery_date'])
          : null,
      deliveryNotes: json['delivery_notes'],
      deliveryPersonnelId: json['delivery_personnel_id'],
      deliveryPersonnelName: json['delivery_personnel_name'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Helper method to safely parse amount from various formats
  static double _parseAmount(dynamic amount) {
    if (amount == null) return 0.0;
    
    if (amount is double) return amount;
    if (amount is int) return amount.toDouble();
    if (amount is String) {
      try {
        return double.parse(amount);
      } catch (e) {
                return 0.0;
      }
    }
    
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_address': customerAddress,
      'total_amount': totalAmount,
      'status': status,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'items': items.map((item) => item.toJson()).toList(),
      'order_date': orderDate.toIso8601String(),
      'delivery_date': deliveryDate?.toIso8601String(),
      'delivery_notes': deliveryNotes,
      'delivery_personnel_id': deliveryPersonnelId,
      'delivery_personnel_name': deliveryPersonnelName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isProcessing => status == 'processing';
  bool get isShipped => status == 'shipped';
  bool get isDelivered => status == 'delivered';
  bool get isCancelled => status == 'cancelled';

  bool get isPaid => paymentStatus == 'completed';
  bool get isPaymentPending => paymentStatus == 'pending';
  bool get isPaymentFailed => paymentStatus == 'failed';

  OrderModel copyWith({
    int? id,
    String? orderNumber,
    int? customerId,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    double? totalAmount,
    String? status,
    String? paymentStatus,
    String? paymentMethod,
    List<OrderItemModel>? items,
    DateTime? orderDate,
    DateTime? deliveryDate,
    String? deliveryNotes,
    int? deliveryPersonnelId,
    String? deliveryPersonnelName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      items: items ?? this.items,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      deliveryPersonnelId: deliveryPersonnelId ?? this.deliveryPersonnelId,
      deliveryPersonnelName: deliveryPersonnelName ?? this.deliveryPersonnelName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class OrderItemModel {
  final int id;
  final int productId;
  final String productName;
  final String productImage;
  final double price;
  final int quantity;
  final double total;

  OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'],
      productId: json['product_id'],
      productName: json['product_name'] ?? '',
      productImage: json['product_image'] ?? '',
      price: _parseAmount(json['price']),
      quantity: json['quantity'] ?? 0,
      total: _parseAmount(json['total']),
    );
  }

  // Helper method to safely parse amount from various formats
  static double _parseAmount(dynamic amount) {
    if (amount == null) return 0.0;
    
    if (amount is double) return amount;
    if (amount is int) return amount.toDouble();
    if (amount is String) {
      try {
        return double.parse(amount);
      } catch (e) {
                return 0.0;
      }
    }
    
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'product_image': productImage,
      'price': price,
      'quantity': quantity,
      'total': total,
    };
  }
} 