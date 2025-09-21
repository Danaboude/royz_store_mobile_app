class PaymentModel {
  final int paymentId;
  final int orderId;
  final double amount;
  final double commissionRate;
  final double commissionAmount;
  final double netAmount;
  final String paymentStatus;
  final DateTime? paymentDate;
  final String? paymentMethod;
  final String? notes;
  final DateTime createdAt;

  PaymentModel({
    required this.paymentId,
    required this.orderId,
    required this.amount,
    required this.commissionRate,
    required this.commissionAmount,
    required this.netAmount,
    required this.paymentStatus,
    this.paymentDate,
    this.paymentMethod,
    this.notes,
    required this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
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

    // Helper function to safely convert to int
    int safeToInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        try {
          return int.parse(value);
        } catch (e) {
          return 0;
        }
      }
      return 0;
    }

    return PaymentModel(
      paymentId: safeToInt(json['payment_id']),
      orderId: safeToInt(json['order_id']),
      amount: safeToDouble(json['amount']),
      commissionRate: safeToDouble(json['commission_rate']),
      commissionAmount: safeToDouble(json['commission_amount']),
      netAmount: safeToDouble(json['net_amount']),
      paymentStatus: json['payment_status']?.toString() ?? 'pending',
      paymentDate: json['payment_date'] != null
          ? DateTime.parse(json['payment_date'] as String)
          : null,
      paymentMethod: json['payment_method']?.toString(),
      notes: json['notes']?.toString(),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_id': paymentId,
      'order_id': orderId,
      'amount': amount,
      'commission_rate': commissionRate,
      'commission_amount': commissionAmount,
      'net_amount': netAmount,
      'payment_status': paymentStatus,
      'payment_date': paymentDate?.toIso8601String(),
      'payment_method': paymentMethod,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Status getters
  bool get isPaid => paymentStatus == 'paid';
  bool get isPending => paymentStatus == 'pending';
  bool get isCancelled => paymentStatus == 'cancelled';
  bool get isFailed => paymentStatus == 'failed';

  // Status color
  String get statusColor {
    switch (paymentStatus.toLowerCase()) {
      case 'paid':
        return '#4CAF50'; // Green
      case 'pending':
        return '#FF9800'; // Orange
      case 'cancelled':
        return '#F44336'; // Red
      case 'failed':
        return '#F44336'; // Red
      default:
        return '#9E9E9E'; // Grey
    }
  }

  PaymentModel copyWith({
    int? paymentId,
    int? orderId,
    double? amount,
    double? commissionRate,
    double? commissionAmount,
    double? netAmount,
    String? paymentStatus,
    DateTime? paymentDate,
    String? paymentMethod,
    String? notes,
    DateTime? createdAt,
  }) {
    return PaymentModel(
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      commissionRate: commissionRate ?? this.commissionRate,
      commissionAmount: commissionAmount ?? this.commissionAmount,
      netAmount: netAmount ?? this.netAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class PaymentSummary {
  final double totalAmount;
  final double totalCommission;
  final double totalNet;
  final int totalPayments;
  final int paidPayments;
  final int pendingPayments;
  final int cancelledPayments;

  PaymentSummary({
    required this.totalAmount,
    required this.totalCommission,
    required this.totalNet,
    required this.totalPayments,
    required this.paidPayments,
    required this.pendingPayments,
    required this.cancelledPayments,
  });

  factory PaymentSummary.fromPayments(List<PaymentModel> payments) {
    double totalAmount = 0;
    double totalCommission = 0;
    double totalNet = 0;
    int paidCount = 0;
    int pendingCount = 0;
    int cancelledCount = 0;

    for (var payment in payments) {
      totalAmount += payment.amount;
      totalCommission += payment.commissionAmount;
      totalNet += payment.netAmount;

      switch (payment.paymentStatus.toLowerCase()) {
        case 'paid':
          paidCount++;
          break;
        case 'pending':
          pendingCount++;
          break;
        case 'cancelled':
        case 'failed':
          cancelledCount++;
          break;
      }
    }

    return PaymentSummary(
      totalAmount: totalAmount,
      totalCommission: totalCommission,
      totalNet: totalNet,
      totalPayments: payments.length,
      paidPayments: paidCount,
      pendingPayments: pendingCount,
      cancelledPayments: cancelledCount,
    );
  }
} 