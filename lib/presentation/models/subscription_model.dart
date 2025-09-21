import 'package:equatable/equatable.dart';

enum SubscriptionStatus {
  active,
  inactive,
  pending,
  cancelled,
  expired,
  suspended
}

enum SubscriptionType {
  basic,
  premium,
  enterprise,
  custom
}

enum BillingCycle {
  monthly,
  quarterly,
  yearly,
  custom
}

enum PaymentStatus {
  paid,
  pending,
  failed,
  refunded,
  cancelled
}

class SubscriptionFilter extends Equatable {
  final SubscriptionStatus? status;
  final SubscriptionType? type;
  final BillingCycle? billingCycle;
  final DateTime? startDate;
  final DateTime? endDate;

  const SubscriptionFilter({
    this.status,
    this.type,
    this.billingCycle,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [status, type, billingCycle, startDate, endDate];
}

class SubscriptionItem extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final int quantity;
  final String unit;

  const SubscriptionItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
  });

  factory SubscriptionItem.fromJson(Map<String, dynamic> json) {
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

    return SubscriptionItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: safeToDouble(json['price']),
      quantity: json['quantity'] ?? 1,
      unit: json['unit']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'unit': unit,
    };
  }

  @override
  List<Object?> get props => [id, name, description, price, quantity, unit];
}

class SubscriptionPayment extends Equatable {
  final String id;
  final double amount;
  final PaymentStatus status;
  final DateTime dueDate;
  final DateTime? paidDate;
  final String? transactionId;
  final String? paymentMethod;

  const SubscriptionPayment({
    required this.id,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.paidDate,
    this.transactionId,
    this.paymentMethod,
  });

  factory SubscriptionPayment.fromJson(Map<String, dynamic> json) {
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

    return SubscriptionPayment(
      id: json['id']?.toString() ?? '',
      amount: safeToDouble(json['amount']),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.pending,
      ),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : DateTime.now(),
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate'] as String) : null,
      transactionId: json['transactionId']?.toString(),
      paymentMethod: json['paymentMethod']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'status': status.name,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'transactionId': transactionId,
      'paymentMethod': paymentMethod,
    };
  }

  @override
  List<Object?> get props => [
    id, amount, status, dueDate, paidDate, transactionId, paymentMethod
  ];
}

class Subscription extends Equatable {
  final String id;
  final String customerId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final SubscriptionType type;
  final SubscriptionStatus status;
  final BillingCycle billingCycle;
  final double monthlyPrice;
  final double totalPrice;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? nextBillingDate;
  final List<SubscriptionItem> items;
  final List<SubscriptionPayment> payments;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Subscription({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.type,
    required this.status,
    required this.billingCycle,
    required this.monthlyPrice,
    required this.totalPrice,
    required this.startDate,
    required this.endDate,
    this.nextBillingDate,
    required this.items,
    required this.payments,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      customerEmail: json['customerEmail'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      type: SubscriptionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => SubscriptionType.basic,
      ),
      status: SubscriptionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SubscriptionStatus.pending,
      ),
      billingCycle: BillingCycle.values.firstWhere(
        (e) => e.name == json['billingCycle'],
        orElse: () => BillingCycle.monthly,
      ),
      monthlyPrice: (json['monthlyPrice'] ?? 0.0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      nextBillingDate: json['nextBillingDate'] != null 
          ? DateTime.parse(json['nextBillingDate']) 
          : null,
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => SubscriptionItem.fromJson(item))
          .toList() ?? [],
      payments: (json['payments'] as List<dynamic>?)
          ?.map((payment) => SubscriptionPayment.fromJson(payment))
          .toList() ?? [],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'type': type.name,
      'status': status.name,
      'billingCycle': billingCycle.name,
      'monthlyPrice': monthlyPrice,
      'totalPrice': totalPrice,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'nextBillingDate': nextBillingDate?.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'payments': payments.map((payment) => payment.toJson()).toList(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Subscription copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    SubscriptionType? type,
    SubscriptionStatus? status,
    BillingCycle? billingCycle,
    double? monthlyPrice,
    double? totalPrice,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? nextBillingDate,
    List<SubscriptionItem>? items,
    List<SubscriptionPayment>? payments,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      type: type ?? this.type,
      status: status ?? this.status,
      billingCycle: billingCycle ?? this.billingCycle,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      items: items ?? this.items,
      payments: payments ?? this.payments,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, customerId, customerName, customerEmail, customerPhone,
    type, status, billingCycle, monthlyPrice, totalPrice,
    startDate, endDate, nextBillingDate, items, payments,
    notes, createdAt, updatedAt
  ];
} 