import '../../core/services/api_service.dart';

class SubscriptionsService {
  final ApiService _apiService = ApiService();

  // Get vendor subscription status
  Future<Map<String, dynamic>> getVendorSubscriptionStatus() async {
    try {
      final response = await _apiService.get('/subscriptions/vendor-status');
      final data = response.data;
      
      if (data['success'] != true || data['data'] == null) {
        throw Exception(data['message'] ?? 'Failed to fetch vendor subscription status');
      }
      
      return data['data'];
    } catch (e) {
            rethrow;
    }
  }

  // Get all subscription packages
  Future<List<Map<String, dynamic>>> getAllSubscriptionPackages() async {
    try {
      final response = await _apiService.get('/subscriptions/packages');
      final data = response.data;
      
      // Handle both direct array response and wrapped response
      List<dynamic> packagesData;
      if (data is List) {
        // Direct array response
        packagesData = data;
      } else if (data['success'] == true && data['data'] != null) {
        // Wrapped response with success/data structure
        packagesData = data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch subscription packages');
      }
      
      return List<Map<String, dynamic>>.from(packagesData);
    } catch (e) {
            rethrow;
    }
  }

  // Get subscription packages by vendor type
  Future<List<Map<String, dynamic>>> getSubscriptionPackagesByVendorType(int vendorTypeId) async {
    try {
            final response = await _apiService.get('/subscriptions/packages/vendor-type/$vendorTypeId');
      final data = response.data;
      
            // Handle both direct array response and wrapped response
      List<dynamic> packagesData;
      if (data is List) {
        // Direct array response
        packagesData = data;
      } else if (data['success'] == true && data['data'] != null) {
        // Wrapped response with success/data structure
        packagesData = data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch packages for vendor type');
      }
      
            return List<Map<String, dynamic>>.from(packagesData);
    } catch (e) {
            rethrow;
    }
  }

  // Get current vendor's subscriptions
  Future<List<Map<String, dynamic>>> getVendorSubscriptions() async {
    try {
      final response = await _apiService.get('/subscriptions/my-subscriptions');
      final data = response.data;
      
      // Handle both direct array response and wrapped response
      List<dynamic> subscriptionsData;
      if (data is List) {
        // Direct array response
        subscriptionsData = data;
      } else if (data['success'] == true && data['data'] != null) {
        // Wrapped response with success/data structure
        subscriptionsData = data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch vendor subscriptions');
      }
      
      return List<Map<String, dynamic>>.from(subscriptionsData);
    } catch (e) {
            rethrow;
    }
  }

  // Subscribe to a package
  Future<Map<String, dynamic>> subscribeToPackage(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.post('/subscriptions/subscribe', data: payload);
      final data = response.data;
      
      // Check if response is successful (status 201 or 200)
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Return the data directly if it contains subscription info
        if (data['subscription'] != null) {
          return data;
        } else if (data['data'] != null) {
          return data['data'];
        } else {
          return data;
        }
      } else {
        throw Exception(data['error'] ?? data['message'] ?? 'Failed to subscribe to package');
      }
    } catch (e) {
            rethrow;
    }
  }

  // Cancel subscription
  Future<Map<String, dynamic>> cancelSubscription(String subscriptionId, {String? reason}) async {
    try {
      final payload = <String, dynamic>{'subscription_id': subscriptionId};
      if (reason != null) {
        payload['reason'] = reason;
      }
      
      final response = await _apiService.post('/subscriptions/cancel', data: payload);
      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to cancel subscription');
      }
      
      return data;
    } catch (e) {
            rethrow;
    }
  }

  // Renew subscription
  Future<Map<String, dynamic>> renewSubscription(String subscriptionId, {double? newPrice}) async {
    try {
      final payload = <String, dynamic>{'subscription_id': subscriptionId};
      if (newPrice != null) {
        payload['new_price'] = newPrice.toString();
      }
      
      final response = await _apiService.post('/subscriptions/renew', data: payload);
      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to renew subscription');
      }
      
      return data;
    } catch (e) {
            rethrow;
    }
  }

  // Upgrade subscription
  Future<Map<String, dynamic>> upgradeSubscription(String subscriptionId, int newPackageId) async {
    try {
      final payload = <String, dynamic>{
        'subscription_id': subscriptionId,
        'new_package_id': newPackageId,
      };
      
      final response = await _apiService.post('/subscriptions/upgrade', data: payload);
      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to upgrade subscription');
      }
      
      return data;
    } catch (e) {
            rethrow;
    }
  }

  // Check if vendor can perform actions (edit/delete products)
  Future<Map<String, dynamic>> checkVendorPermissions() async {
    try {
      final response = await _apiService.get('/subscriptions/vendor-permissions');
      final data = response.data;
      
      if (data['success'] != true || data['data'] == null) {
        throw Exception(data['message'] ?? 'Failed to fetch vendor permissions');
      }
      
      return data['data'];
    } catch (e) {
            // Return default permissions if API fails
      return {
        'canEditProducts': false,
        'canDeleteProducts': false,
        'canAddProducts': false,
        'subscriptionStatus': 'expired',
        'productLimit': 0,
        'currentProducts': 0,
        'message': 'Unable to verify subscription status'
      };
    }
  }

  // Check if subscription is active and within limits
  bool isSubscriptionValid(Map<String, dynamic> subscriptionData) {
    final status = subscriptionData['subscriptionStatus']?.toString().toLowerCase() ?? 'expired';
    final currentProducts = subscriptionData['currentProducts'] ?? 0;
    final productLimit = subscriptionData['productLimit'] ?? 0;
    
    return status == 'active' && currentProducts < productLimit;
  }
}