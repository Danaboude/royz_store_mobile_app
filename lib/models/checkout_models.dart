class CheckoutForm {
  String name;
  String phone;
  String countryCode;
  String region;
  String address;
  String addressDetails;
  String notes;
  String paymentMethod; // 'cash' or 'card'
  String? couponCode;
  int? deliveryAddressId;
  int? deliveryZoneId;
  double? deliveryFee;
  List<Map<String, dynamic>>? cartItems;

  CheckoutForm({
    required this.name,
    required this.phone,
    required this.countryCode,
    required this.region,
    required this.address,
    required this.addressDetails,
    required this.notes,
    required this.paymentMethod,
    this.couponCode,
    this.deliveryAddressId,
    this.deliveryZoneId,
    this.deliveryFee,
    this.cartItems,
  });
}

class DeliveryZone {
  final int zoneId;
  final String nameEn;
  final String nameAr;
  final double deliveryFee;
  final int estimatedDeliveryTime;

  DeliveryZone({
    required this.zoneId,
    required this.nameEn,
    required this.nameAr,
    required this.deliveryFee,
    required this.estimatedDeliveryTime,
  });

  factory DeliveryZone.fromJson(Map<String, dynamic> json) => DeliveryZone(
        zoneId: json['zone_id'] as int,
        nameEn: json['name_en'] as String,
        nameAr: json['name_ar'] as String,
        deliveryFee: double.tryParse(json['delivery_fee'].toString()) ?? 0.0,
        estimatedDeliveryTime: int.tryParse(json['estimated_delivery_time'].toString()) ?? 0,
      );
}

class AddressModel {
  final int? id;
  final String address;
  final String phone;

  AddressModel({this.id, required this.address, required this.phone});

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
        id: json['address_id'] as int?,
        address: json['address'] as String,
        phone: json['phone'] as String,
      );
}

class CouponResult {
  final bool valid;
  final String? code;
  final double? discountPercentage;
  final double? discountAmount;
  final double? minOrderAmount;
  final int? maxUses;
  final int? usedCount;
  final String? expireAt;
  final bool? isActive;
  final String? reason;
  final String? error;

  CouponResult({
    required this.valid,
    this.code,
    this.discountPercentage,
    this.discountAmount,
    this.minOrderAmount,
    this.maxUses,
    this.usedCount,
    this.expireAt,
    this.isActive,
    this.reason,
    this.error,
  });

  factory CouponResult.fromJson(Map<String, dynamic> json) => CouponResult(
        valid: json['valid'] ?? false,
        code: json['code'],
        discountPercentage: json['discount_percentage'] != null
            ? double.tryParse(json['discount_percentage'].toString())
            : null,
        discountAmount: json['discount_amount'] != null
            ? double.tryParse(json['discount_amount'].toString())
            : null,
        minOrderAmount: json['min_order_amount'] != null
            ? double.tryParse(json['min_order_amount'].toString())
            : null,
        maxUses: json['max_uses'] as int?,
        usedCount: json['used_count'] as int?,
        expireAt: json['expire_at'],
        isActive: json['is_active'] == 1 || json['is_active'] == true,
        reason: json['reason'],
        error: json['error'],
      );
} 