import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/services/api_service.dart';

class SubscriptionService {
  static const String _baseUrl = ApiService.baseUrl;

  Future<Map<String, dynamic>> getSubscriptionStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/subscriptions/vendor-status'),
    //    headers: await ApiService.getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        }
      }

      // Return default values if API fails
      return {
        'hasSubscription': false,
        'status': 'no_subscription',
        'message': 'No active subscription found',
        'productLimit': 0,
        'max_products': 0,
        'currentProducts': 0,
        'remainingProducts': 0,
        'warningLevel': 'none',
      };
    } catch (e) {
            return {
        'hasSubscription': false,
        'status': 'error',
        'message': 'Failed to fetch subscription status',
        'productLimit': 0,
        'max_products': 0,
        'currentProducts': 0,
        'remainingProducts': 0,
        'warningLevel': 'none',
      };
    }
  }

  Future<bool> canAddProduct() async {
    final status = await getSubscriptionStatus();
    
    if (!status['hasSubscription']) {
      return false;
    }
    
    if (status['status'] == 'expired') {
      return false;
    }
    
    final productLimit = status['max_products'] ?? 0;
    final currentProducts = status['currentProducts'] ?? 0;
    
    return productLimit == 0 || currentProducts < productLimit;
  }

  Future<String> getSubscriptionMessage() async {
    final status = await getSubscriptionStatus();
    
    if (!status['hasSubscription']) {
      return 'You need to subscribe to a package to add products.';
    }
    
    if (status['status'] == 'expired') {
      return 'Your subscription has expired. Please renew to continue adding products.';
    }
    
    final productLimit = status['max_products'] ?? 0;
    final currentProducts = status['currentProducts'] ?? 0;
    
    if (productLimit > 0 && currentProducts >= productLimit) {
      return 'You have reached your maximum allowed products. Please upgrade your subscription to add more.';
    }
    
    return status['message'] ?? 'Subscription active';
  }
} 