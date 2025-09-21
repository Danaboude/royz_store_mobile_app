import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  ready,
  outForDelivery,
  delivered,
  cancelled,
  returned,
}

enum OrderFilter {
  all,
  pending,
  confirmed,
  processing,
  ready,
  outForDelivery,
  delivered,
  cancelled,
  returned,
}

class OrderItem extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final int quantity;
  final String? imageUrl;

  const OrderItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.quantity,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double safeToDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return 0.0;
        }
      }
      return 0.0;
    }

    return OrderItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: safeToDouble(json['price']),
      quantity: json['quantity'] ?? 0,
      imageUrl: json['image_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'image_url': imageUrl,
    };
  }

  @override
  List<Object?> get props => [id, name, description, price, quantity, imageUrl];
}

class Order extends Equatable {
  final String id;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String deliveryAddress;
  final List<OrderItem> items;
  final OrderStatus status;
  final String paymentMethod;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.deliveryAddress,
    required this.items,
    required this.status,
    required this.paymentMethod,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double safeToDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return 0.0;
        }
      }
      return 0.0;
    }

    return Order(
      id: json['order_id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? 'N/A',
      customerEmail: json['customer_email']?.toString() ?? 'N/A',
      deliveryAddress: json['delivery_address']?.toString() ?? 'N/A',
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [
        // Create a default item if no items are provided
        OrderItem(
          id: 'default',
          name: 'Order Items',
          description: 'Order items not available',
          price: safeToDouble(json['total']),
          quantity: 1,
        ),
      ],
      status: OrderStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      paymentMethod: json['payment_method']?.toString() ?? '',
      subtotal: safeToDouble(json['subtotal'] ?? json['total']), // Fallback to total if subtotal not available
      deliveryFee: safeToDouble(json['delivery_fee']),
      tax: safeToDouble(json['tax']),
      total: safeToDouble(json['total']),
      createdAt: json['placed_at'] != null 
          ? DateTime.parse(json['placed_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'delivery_address': deliveryAddress,
      'items': items.map((item) => item.toJson()).toList(),
      'status': status.name,
      'payment_method': paymentMethod,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'tax': tax,
      'total': total,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Order copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? deliveryAddress,
    List<OrderItem>? items,
    OrderStatus? status,
    String? paymentMethod,
    double? subtotal,
    double? deliveryFee,
    double? tax,
    double? total,
    DateTime? createdAt,
  }) {
    return Order(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      items: items ?? this.items,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerName,
        customerPhone,
        customerEmail,
        deliveryAddress,
        items,
        status,
        paymentMethod,
        subtotal,
        deliveryFee,
        tax,
        total,
        createdAt,
      ];
} 