

import 'package:ecommerce_mobile/core/services/api_service.dart';
import 'package:ecommerce_mobile/presentation/models/order_model.dart';

class OrdersService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getVendorOrders({
    int page = 1, 
    int limit = 20, 
    String? search, 
    String? status
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      
      if (status != null && status.isNotEmpty && status != 'all') {
        queryParams['status'] = status;
      }

      final response = await _apiService.get('/orders', queryParameters: queryParams);
      final data = response.data;
      
      
      if (data['success'] == true && data['data'] != null) {
        final ordersData = data['data'] as List<dynamic>;
        
        // Extract pagination data from the API response
        final pagination = data['pagination'] as Map<String, dynamic>?;
        final total = pagination?['total'] ?? ordersData.length;
        final currentPage = pagination?['page'] ?? page;
        final totalPages = pagination?['totalPages'] ?? 1;
        
        // Return the full response structure that the bloc expects
        return {
          'orders': data['data'],
          'total': total,
          'page': currentPage,
          'pageSize': limit,
          'totalPages': totalPages,
        };
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch orders');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVendorOrderById(String orderId) async {
    try {
      final response = await _apiService.get('/orders/$orderId');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch order details');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      final response = await _apiService.post('/orders/vendor-update-status', data: {
        'order_id': int.parse(orderId),
        'status': status,
      });

      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to update order status');
      }
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<void> bulkUpdateVendorOrderStatus({
    required List<String> orderIds, 
    required String status
  }) async {
    try {
      final response = await _apiService.post('/orders/vendor-bulk-update-status', data: {
        'order_ids': orderIds.map((id) => int.parse(id)).toList(),
        'status': status,
      });

      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to bulk update order status');
      }
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAvailableDeliveryForVendor(String orderId) async {
    try {
      final response = await _apiService.get('/orders/$orderId/available-delivery');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch available delivery personnel');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<void> assignDeliveryToOrder({
    required String orderId, 
    required String deliveryId, 
    String? estimatedPickupTime, 
    String? notes
  }) async {
    try {
      final response = await _apiService.post('/orders/vendor-assign-delivery', data: {
        'order_id': int.parse(orderId),
        'delivery_id': int.parse(deliveryId),
        if (estimatedPickupTime != null) 'estimated_pickup_time': estimatedPickupTime,
        if (notes != null) 'notes': notes,
      });

      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to assign delivery');
      }
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getOrderStatistics() async {
    try {
      final response = await _apiService.get('/orders/statistics');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch order statistics');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  // Helper method to get orders as a simple list
  Future<List<Order>> getOrders({
    int page = 1, 
    int limit = 20, 
    String? search, 
    String? status
  }) async {
    final result = await getVendorOrders(
      page: page, 
      limit: limit, 
      search: search, 
      status: status
    );
    final ordersData = result['orders'] as List<dynamic>;
    return ordersData.map((orderData) => Order.fromJson(orderData as Map<String, dynamic>)).toList();
  }
}