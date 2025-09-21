import 'package:ecommerce_mobile/core/models/payment_model.dart';
import 'package:ecommerce_mobile/core/services/api_service.dart';


class PaymentsService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getVendorPayments({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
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

      final response = await _apiService.get('/vendor/payments', queryParameters: queryParams);
      final data = response.data;
      
            if (data['success'] == true && data['data'] != null) {
        final paymentsData = data['data'] as List<dynamic>;
                // Extract pagination data from the API response
        final pagination = data['pagination'] as Map<String, dynamic>?;
        final total = pagination?['total'] ?? paymentsData.length;
        final currentPage = pagination?['page'] ?? page;
        final totalPages = pagination?['totalPages'] ?? 1;
        
        return {
          'payments': data['data'],
          'total': total,
          'page': currentPage,
          'pageSize': limit,
          'totalPages': totalPages,
          'pagination': data['pagination'],
        };
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch payments');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVendorPaymentById(String paymentId) async {
    try {
      final response = await _apiService.get('/vendor/payments/$paymentId');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch payment details');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVendorPaymentSummary() async {
    try {
      final response = await _apiService.get('/vendor/payments/summary');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch payment summary');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<void> requestWithdrawal({
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      final response = await _apiService.post('/vendor/payments/withdrawal-request', data: {
        'amount': amount,
        'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
      });

      final data = response.data;
      
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to submit withdrawal request');
      }
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> exportPayments({
    String? search,
    String? status,
    String format = 'excel',
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'format': format,
      };
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      
      if (status != null && status.isNotEmpty && status != 'all') {
        queryParams['status'] = status;
      }

            // Try the primary export endpoint first
      try {
        final response = await _apiService.get('/vendor/export-my-payments', queryParameters: queryParams);
        final data = response.data;
        
                if (data['success'] == true) {
          // If data['data'] is a list, wrap it in a map with the expected structure
          if (data['data'] is List) {
            return {
              'payments': data['data'],
              'total': data['total'] ?? data['data'].length,
              'format': data['format'] ?? format,
              'message': data['message'] ?? 'Payments exported successfully',
            };
          }
          // If data['data'] is already a map, return it as is
          return data['data'] ?? data;
        }
        
        throw Exception(data['message'] ?? 'Failed to export payments');
      } catch (e) {
                // If the primary endpoint fails with 403, try the alternative endpoint
        if (e.toString().contains('403')) {
                    try {
            final alternativeResponse = await _apiService.get('/vendor/payments/export', queryParameters: queryParams);
            final alternativeData = alternativeResponse.data;
            
                        if (alternativeData['success'] == true) {
              // If alternativeData['data'] is a list, wrap it in a map with the expected structure
              if (alternativeData['data'] is List) {
                return {
                  'payments': alternativeData['data'],
                  'total': alternativeData['total'] ?? alternativeData['data'].length,
                  'format': alternativeData['format'] ?? format,
                  'message': alternativeData['message'] ?? 'Payments exported successfully',
                };
              }
              // If alternativeData['data'] is already a map, return it as is
              return alternativeData['data'] ?? alternativeData;
            }
            
            throw Exception(alternativeData['message'] ?? 'Failed to export payments');
          } catch (alternativeError) {
                        throw e; // Throw the original error
          }
        } else {
          rethrow; // Re-throw the original error
        }
      }
    } catch (e) {
            if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (e.toString().contains('403')) {
        throw Exception('Access denied. You do not have permission to export payments. Please contact support.');
      } else if (e.toString().contains('404')) {
        throw Exception('Export service not available. Please try again later.');
      } else if (e.toString().contains('500')) {
        throw Exception('Server error occurred while exporting. Please try again later.');
      }
      
      // Check if it's a network error
      if (e.toString().contains('Connection') || e.toString().contains('timeout')) {
        throw Exception('Network error. Please check your internet connection and try again.');
      }
      
      rethrow;
    }
  }

  // Helper method to get payments as a simple list
  Future<List<PaymentModel>> getPayments({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
  }) async {
    final result = await getVendorPayments(
      page: page,
      limit: limit,
      search: search,
      status: status,
    );
    final paymentsData = result['payments'] as List<dynamic>;
    return paymentsData.map((paymentData) => PaymentModel.fromJson(paymentData as Map<String, dynamic>)).toList();
  }

  // Helper method to calculate summary statistics
  Map<String, double> calculateSummary(List<PaymentModel> payments) {
    double totalAmount = 0;
    double totalCommission = 0;
    double totalNet = 0;

    for (final payment in payments) {
      totalAmount += payment.amount;
      totalCommission += payment.commissionAmount;
      totalNet += payment.netAmount;
    }

    return {
      'totalAmount': totalAmount,
      'totalCommission': totalCommission,
      'totalNet': totalNet,
    };
  }

  // Check if user has export permissions
  Future<bool> hasExportPermission() async {
    try {
      final response = await _apiService.get('/vendor/permissions');
      final data = response.data;
      
            if (data['success'] == true && data['data'] != null) {
        final permissions = data['data'] as Map<String, dynamic>;
        final canExport = permissions['can_export_payments'] == true;
                return canExport;
      }
      
            return false;
    } catch (e) {
            return false;
    }
  }
} 