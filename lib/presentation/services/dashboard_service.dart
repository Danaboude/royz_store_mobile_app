import '../../../core/services/api_service.dart';

class DashboardService {
  final ApiService _apiService = ApiService();
  
  void printLongText(String text) {
    const int chunkSize = 800;
    for (int i = 0; i < text.length; i += chunkSize) {
      int endIndex = (i + chunkSize < text.length) ? i + chunkSize : text.length;
          }
  }
  
  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return '';
    
    String dateString = dateValue.toString();
    final date = DateTime.tryParse(dateString);
    if (date == null) {
      return dateString;
    }
    return '${date.month}/${date.day}/${date.year}';
  }

  int _parseIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  double _parseDoubleValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Future<String> _getCurrentVendorId() async {
    try {
      // Try to get vendor ID from the products endpoint response
      final response = await _apiService.get('/vendor/vendor-products?page=1&limit=1');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final responseData = data['data'] as Map<String, dynamic>;
          final products = responseData['products'] as List<dynamic>? ?? [];
          if (products.isNotEmpty) {
            final product = products[0] as Map<String, dynamic>;
            return product['vendor_id'].toString();
          }
        }
      }
      // Fallback to a default vendor ID if products fetch fails
      return '123'; // This should be replaced with actual vendor ID
    } catch (e) {
            return '123'; // Fallback
    }
  }
  
  Future<Map<String, dynamic>> getVendorAnalytics() async {
    try {
      // Get the current vendor ID from the API service
      final vendorId = await _getCurrentVendorId();
      final response = await _apiService.get('/statistics/vendor-analytics/$vendorId');
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final vendorData = data['data']['vendor'] as Map<String, dynamic>? ?? {};
          final monthlyPerformance = data['data']['monthlyPerformance'] as List<dynamic>? ?? [];
          final topProducts = data['data']['topProducts'] as List<dynamic>? ?? [];
          
          return {
            'vendor': vendorData,
            'monthlyPerformance': monthlyPerformance,
            'topProducts': topProducts,
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch vendor analytics');
        }
      } else {
        throw Exception('Failed to fetch vendor analytics: ${response.statusCode}');
      }
    } catch (e) {
      printLongText('Error in getVendorAnalytics: $e');
      // Return empty data structure instead of throwing
      return {
        'vendor': {
          'vendor_name': 'Vendor',
          'vendor_email': '',
          'vendor_phone': '',
          'vendor_type': '',
          'total_products': 0,
          'total_orders': 0,
          'total_revenue': 0.0,
          'total_commission': 0.0,
          'total_net': 0.0,
          'paid_payments': 0,
          'pending_payments': 0,
          'cancelled_payments': 0,
        },
        'monthlyPerformance': [],
        'topProducts': [],
      };
    }
  }

  Future<Map<String, dynamic>> getVendorAnalyticsById(int vendorId) async {
    try {
      final response = await _apiService.get('/statistics/vendor-analytics/$vendorId');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['success'] == true && data['data'] != null) {
          final vendorData = data['data']['vendor'] ?? {};
          final monthlyPerformance = data['data']['monthlyPerformance'] ?? [];
          final topProducts = data['data']['topProducts'] ?? [];
          
          return {
            'vendor': vendorData,
            'monthlyPerformance': monthlyPerformance,
            'topProducts': topProducts,
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch vendor analytics');
        }
      } else {
        throw Exception('Failed to fetch vendor analytics: ${response.statusCode}');
      }
    } catch (e) {
      printLongText('Error in getVendorAnalyticsById: $e');
      return {
        'vendor': {
          'vendor_name': 'Vendor',
          'vendor_email': '',
          'vendor_phone': '',
          'business_type': '',
          'total_products': 0,
          'total_orders': 0,
          'total_revenue': 0.0,
          'total_commission': 0.0,
        },
        'monthlyPerformance': [],
        'topProducts': [],
      };
    }
  }

  // Get recent orders for dashboard
  Future<Map<String, dynamic>> getRecentOrders({int limit = 5}) async {
    try {
      final params = {'page': 1, 'limit': limit};
      final response = await _apiService.get('/orders', queryParameters: params);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] && data['data']) {
          return {
            'success': true,
            'orders': data['data'] ?? [],
            'total': data['total'] ?? 0,
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch recent orders');
        }
      } else {
        throw Exception('Failed to fetch recent orders: ${response.statusCode}');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
        'orders': [],
        'total': 0,
      };
    }
  }

  // Get top products for dashboard
  Future<Map<String, dynamic>> getTopProducts({int limit = 5}) async {
    try {
      final params = {'page': 1, 'limit': limit};
      final response = await _apiService.get('/vendor/products', queryParameters: params);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] && data['data']) {
          return {
            'success': true,
            'products': data['data']['products'] ?? [],
            'total': data['data']['total'] ?? 0,
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch top products');
        }
      } else {
        throw Exception('Failed to fetch top products: ${response.statusCode}');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
        'products': [],
        'total': 0,
      };
    }
  }
} 