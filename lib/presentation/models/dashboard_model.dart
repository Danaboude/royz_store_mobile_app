import 'package:equatable/equatable.dart';

class VendorAnalytics extends Equatable {
  final VendorInfo vendor;
  final List<MonthlyPerformance> monthlyPerformance;
  final List<TopProduct> topProducts;

  const VendorAnalytics({
    required this.vendor,
    required this.monthlyPerformance,
    required this.topProducts,
  });

  factory VendorAnalytics.fromJson(Map<String, dynamic> json) {
    return VendorAnalytics(
      vendor: VendorInfo.fromJson(json['vendor'] ?? {}),
      monthlyPerformance: (json['monthlyPerformance'] as List?)
          ?.map((item) => MonthlyPerformance.fromJson(item))
          .toList() ?? [],
      topProducts: (json['topProducts'] as List?)
          ?.map((item) => TopProduct.fromJson(item))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vendor': vendor.toJson(),
      'monthlyPerformance': monthlyPerformance.map((item) => item.toJson()).toList(),
      'topProducts': topProducts.map((item) => item.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [vendor, monthlyPerformance, topProducts];
}

class VendorInfo extends Equatable {
  final String vendorName;
  final String vendorEmail;
  final String vendorPhone;
  final String vendorType;
  final double commissionRate;
  final int totalProducts;
  final int totalOrders;
  final double totalRevenue;
  final double totalCommission;
  final double totalNet;
  final int paidPayments;
  final int pendingPayments;
  final int cancelledPayments;
  final String subscriptionStatus;
  final String subscriptionEnd;
  final String packageName;
  final double packagePrice;
  final String registrationDate;

  const VendorInfo({
    required this.vendorName,
    required this.vendorEmail,
    required this.vendorPhone,
    required this.vendorType,
    required this.commissionRate,
    required this.totalProducts,
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalCommission,
    required this.totalNet,
    required this.paidPayments,
    required this.pendingPayments,
    required this.cancelledPayments,
    required this.subscriptionStatus,
    required this.subscriptionEnd,
    required this.packageName,
    required this.packagePrice,
    required this.registrationDate,
  });

  factory VendorInfo.fromJson(Map<String, dynamic> json) {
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

    // Helper function to safely convert to string
    String safeToString(dynamic value) {
      if (value == null) {
                return '';
      }
      if (value is String) return value;
      if (value is Map) {
                return value.toString();
      }
      if (value is DateTime) {
        return value.toIso8601String();
      }
      return value.toString();
    }

          try {
                                                                                // Check for any Map values that might be causing the issue
       
      
      // Now create the VendorInfo object
      final vendorName = safeToString(json['vendor_name']);
      final vendorEmail = safeToString(json['vendor_email']);
      final vendorPhone = safeToString(json['vendor_phone']);
      final vendorType = safeToString(json['vendor_type']);
      final commissionRate = safeToDouble(json['commission_rate']);
      final totalProducts = safeToInt(json['total_products']);
      final totalOrders = safeToInt(json['total_orders']);
      final totalRevenue = safeToDouble(json['total_revenue']);
      final totalCommission = safeToDouble(json['total_commission']);
      final totalNet = safeToDouble(json['total_net']);
      final paidPayments = safeToInt(json['paid_payments']);
      final pendingPayments = safeToInt(json['pending_payments']);
      final cancelledPayments = safeToInt(json['cancelled_payments']);
      final subscriptionStatus = safeToString(json['subscription_status']);
      final subscriptionEnd = safeToString(json['subscription_end']);
      final packageName = safeToString(json['package_name']);
      final packagePrice = safeToDouble(json['package_price']);
      final registrationDate = safeToString(json['registration_date']);
      
      final vendorInfo = VendorInfo(
        vendorName: vendorName,
        vendorEmail: vendorEmail,
        vendorPhone: vendorPhone,
        vendorType: vendorType,
        commissionRate: commissionRate,
        totalProducts: totalProducts,
        totalOrders: totalOrders,
        totalRevenue: totalRevenue,
        totalCommission: totalCommission,
        totalNet: totalNet,
        paidPayments: paidPayments,
        pendingPayments: pendingPayments,
        cancelledPayments: cancelledPayments,
        subscriptionStatus: subscriptionStatus,
        subscriptionEnd: subscriptionEnd,
        packageName: packageName,
        packagePrice: packagePrice,
        registrationDate: registrationDate,
      );
            return vendorInfo;
    } catch (e) {
            rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'vendor_name': vendorName,
      'vendor_email': vendorEmail,
      'vendor_phone': vendorPhone,
      'vendor_type': vendorType,
      'commission_rate': commissionRate,
      'total_products': totalProducts,
      'total_orders': totalOrders,
      'total_revenue': totalRevenue,
      'total_commission': totalCommission,
      'total_net': totalNet,
      'paid_payments': paidPayments,
      'pending_payments': pendingPayments,
      'cancelled_payments': cancelledPayments,
      'subscription_status': subscriptionStatus,
      'subscription_end': subscriptionEnd,
      'package_name': packageName,
      'package_price': packagePrice,
      'registration_date': registrationDate,
    };
  }

  @override
  List<Object?> get props => [
        vendorName,
        vendorEmail,
        vendorPhone,
        vendorType,
        commissionRate,
        totalProducts,
        totalOrders,
        totalRevenue,
        totalCommission,
        totalNet,
        paidPayments,
        pendingPayments,
        cancelledPayments,
        subscriptionStatus,
        subscriptionEnd,
        packageName,
        packagePrice,
        registrationDate,
      ];
}

class MonthlyPerformance extends Equatable {
  final String month;
  final int orders;
  final double revenue;
  final double commission;

  const MonthlyPerformance({
    required this.month,
    required this.orders,
    required this.revenue,
    required this.commission,
  });

  factory MonthlyPerformance.fromJson(Map<String, dynamic> json) {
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

    return MonthlyPerformance(
      month: json['month']?.toString() ?? '',
      orders: safeToInt(json['orders']),
      revenue: safeToDouble(json['revenue']),
      commission: safeToDouble(json['commission']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'orders': orders,
      'revenue': revenue,
      'commission': commission,
    };
  }

  @override
  List<Object?> get props => [month, orders, revenue, commission];
}

class TopProduct extends Equatable {
  final int productId;
  final String productName;
  final double price;
  final int timesOrdered;
  final double totalRevenue;

  const TopProduct({
    required this.productId,
    required this.productName,
    required this.price,
    required this.timesOrdered,
    required this.totalRevenue,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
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

    return TopProduct(
      productId: safeToInt(json['id']),
      productName: json['productName']?.toString() ?? '',
      price: 0.0, // Not available in this API
      timesOrdered: safeToInt(json['timesOrdered']),
      totalRevenue: safeToDouble(json['totalRevenue']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'times_ordered': timesOrdered,
      'total_revenue': totalRevenue,
    };
  }

  @override
  List<Object?> get props => [productId, productName, price, timesOrdered, totalRevenue];
} 