import 'package:dio/dio.dart';
import 'dio_client.dart';

class OrdersService {
  static final Dio _dio = DioClient.instance;

  static Future<Map<String, dynamic>> getOrders({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (search != null && search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      final response = await _dio.get(
        '/orders',
        queryParameters: queryParameters,
      );

      final data = response.data;
      
      // Ensure each order has items field
      if (data['data'] != null) {
        for (var order in data['data']) {
          if (order['items'] == null) {
            order['items'] = [];
          }
        }
      }
      
      return data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to fetch orders: $e');
    }
  }

  static Future<Map<String, dynamic>> getOrderById(String orderId) async {
    try {
      final response = await _dio.get('/orders/$orderId');
      final orderData = response.data;
      
      // If the response has a 'data' field, use it, otherwise use the response directly
      final order = orderData['data'] ?? orderData;
      
      // Ensure items is always a list
      if (order['items'] == null) {
        order['items'] = [];
      }
      
      return orderData;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to fetch order details: $e');
    }
  }

  static Future<Map<String, dynamic>> getOrderDeliveryInfo(String orderId) async {
    try {
      final response = await _dio.get('/orders/$orderId/delivery');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to fetch delivery information: $e');
    }
  }

  static Future<Map<String, dynamic>> cancelOrder(String orderId) async {
    try {
      final response = await _dio.patch('/orders/$orderId/cancel');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  static Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timeout. Please check your internet connection.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Server error';
        return Exception('Error $statusCode: $message');
      case DioExceptionType.cancel:
        return Exception('Request was cancelled');
      default:
        return Exception('Network error: ${e.message}');
    }
  }
} 