import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/checkout_models.dart';
import 'dio_client.dart';

class CheckoutService {
  final Dio dio;
  CheckoutService({Dio? dioInstance}) : dio = dioInstance ?? DioClient.instance;

  Future<List<DeliveryZone>> getDeliveryZones() async {
    final url = '/delivery/zones';
    try {
      final response = await dio.get(url);
      final List<dynamic>? zonesData = response.data['data'];
      if (zonesData == null) {
        throw Exception('No delivery zones found');
      }
      return zonesData.map((zone) => DeliveryZone.fromJson(zone)).toList();
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(
          e.response?.data['error'] ?? 'Failed to load delivery zones',
        );
      }
      rethrow;
    }
  }

  Future<CouponResult> validateCoupon(String code, double cartTotal) async {
    final url = '/coupons/code/$code?cart_total=$cartTotal';
    try {
      final response = await dio.get(url);
      return CouponResult.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        return CouponResult.fromJson(e.response?.data);
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtpOrder({
    required String otpCode,
    required String phone,
  }) async {
    const url = '/orders/verify-otp';
    final data = {
      'otp': otpCode,
      'identifier': phone,
      'type': 'order_creation',
    };

    try {
      final response = await dio.post(url, data: data);
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response?.data['error'] ?? 'OTP verification failed');
      }
      rethrow;
    }
  }

  /// Send OTP for order creation
  Future<Map<String, dynamic>> createOrderOtp({required String phone}) async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user_data');
    final user = userStr != null ? jsonDecode(userStr) : null;

    if (user == null) {
      throw Exception('User not found in local storage');
    }

    print('Sending OTP with the following details:');
    print({
      'userId': user['id'],
      'email': user['email'],
      'phone': phone,
      'type': 'order_creation',
    });

    try {
      final response = await dio.post(
        '/orders/sendorderotp',
        data: {
          'userId': user['id'],
          'email': user['email'],
          'phone': phone,
          'type': 'order_creation',
        },
      );

      print('Response from server: ${response.data}');
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      print('Error sending OTP: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createOrder({
    int? deliveryAddressId,
    int? deliveryZoneId,
    String? deliveryFee,
    required String paymentMethod,
    String? couponCode,
    List<Map<String, dynamic>>? cartItems,
  }) async {
    final url = '/orders';
    final data = {
      if (deliveryAddressId != null) 'delivery_address_id': deliveryAddressId,
      if (deliveryZoneId != null) 'delivery_zone_id': deliveryZoneId,
      if (deliveryFee != null) 'delivery_fee': deliveryFee,
      'payment_method': paymentMethod,
      if (couponCode != null && couponCode.isNotEmpty)
        'coupon_code': couponCode,
      'cart_items': cartItems ?? [],
    };
    print(data);
    try {
      final response = await dio.post(url, data: data);
      print(response.data);
      return response.data;
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        throw Exception(e.response?.data['error'] ?? 'Order creation failed');
      }
      rethrow;
    }
  }
}
