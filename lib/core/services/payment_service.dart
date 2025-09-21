import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment_model.dart';
import 'api_config.dart';

class PaymentService {
  // Get vendor payments with pagination and filters - matches vendor-api.ts
  Future<Map<String, dynamic>> getVendorPayments({
    int page = 1,
    int limit = 20,
    String? search,
    String? status,
  }) async {
    try {
      final headers = await ApiConfig.getHeaders();
      
      final queryParameters = <String, dynamic>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      if (status != null && status.isNotEmpty && status != 'all') {
        queryParameters['status'] = status;
      }

      final uri = Uri.parse(ApiConfig.getApiUrl('/vendor/payments')).replace(
        queryParameters: queryParameters,
      );

      final response = await http.get(uri, headers: headers);
            if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Check for success flag like in vendor-api.ts
        if (data['success'] != true || data['data'] == null) {
          throw Exception(data['message'] ?? 'Failed to fetch vendor payments');
        }

        final payments = (data['data'] as List)
            .map((json) => PaymentModel.fromJson(json))
            .toList();

        return {
          'payments': payments,
          'pagination': data['pagination'] ?? {},
          'summary': PaymentSummary.fromPayments(payments),
          'total': data['total'],
          'page': data['page'],
          'pageSize': data['pageSize'],
          'totalPages': data['totalPages'],
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access');
      } else if (response.statusCode == 404) {
        throw Exception('Payments not found');
      } else {
        throw Exception('Failed to load payments');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Get payment details by ID
  Future<PaymentModel> getPaymentDetails(int paymentId) async {
    try {
      final headers = await ApiConfig.getHeaders();
      final uri = Uri.parse(ApiConfig.getApiUrl('/vendor/payments/$paymentId'));
      final response = await http.get(uri, headers: headers);
            if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] != true || data['data'] == null) {
          throw Exception(data['message'] ?? 'Failed to fetch payment details');
        }
        
        return PaymentModel.fromJson(data['data']);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access');
      } else if (response.statusCode == 404) {
        throw Exception('Payment not found');
      } else {
        throw Exception('Failed to load payment details');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Export payments to Excel - matches vendor-api.ts pattern
  Future<String> exportPayments({
    String? search,
    String? status,
    String format = 'excel',
  }) async {
    try {
      final headers = await ApiConfig.getHeaders();
      
      final queryParameters = <String, dynamic>{
        'format': format,
      };

      if (search != null && search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      if (status != null && status.isNotEmpty && status != 'all') {
        queryParameters['status'] = status;
      }

      final uri = Uri.parse(ApiConfig.getApiUrl('/vendor/payments/export')).replace(
        queryParameters: queryParameters,
      );

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        // Return the file URL or data
        return response.body;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access');
      } else {
        throw Exception('Failed to export payments');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Get payment statistics
  Future<PaymentSummary> getPaymentStatistics({
    String? startDate,
    String? endDate,
  }) async {
    try {
      final headers = await ApiConfig.getHeaders();
      
      final queryParameters = <String, dynamic>{};

      if (startDate != null) {
        queryParameters['start_date'] = startDate;
      }

      if (endDate != null) {
        queryParameters['end_date'] = endDate;
      }

      final uri = Uri.parse(ApiConfig.getApiUrl('/vendor/payments/statistics')).replace(
        queryParameters: queryParameters,
      );
      
      final response = await http.get(uri, headers: headers);
            if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] != true || data['data'] == null) {
          throw Exception(data['message'] ?? 'Failed to load payment statistics');
        }
        
        final statsData = data['data'];
        return PaymentSummary(
          totalAmount: _parseAmount(statsData['total_amount']),
          totalCommission: _parseAmount(statsData['total_commission']),
          totalNet: _parseAmount(statsData['total_net']),
          totalPayments: statsData['total_payments'] ?? 0,
          paidPayments: statsData['paid_payments'] ?? 0,
          pendingPayments: statsData['pending_payments'] ?? 0,
          cancelledPayments: statsData['cancelled_payments'] ?? 0,
        );
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access');
      } else {
        throw Exception('Failed to load payment statistics');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Request payment withdrawal
  Future<bool> requestWithdrawal({
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      final headers = await ApiConfig.getHeaders();
      final uri = Uri.parse(ApiConfig.getApiUrl('/vendor/payments/withdrawal-request'));
      
      final body = {
        'amount': amount,
        'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
      };

      final response = await http.post(
        uri,
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access');
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        if (errorData['message'] != null) {
          throw Exception(errorData['message']);
        }
        throw Exception('Invalid request data');
      } else {
        throw Exception('Failed to request withdrawal');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Helper method to safely parse amount from various formats
  static double _parseAmount(dynamic amount) {
    if (amount == null) return 0.0;
    
    if (amount is double) return amount;
    if (amount is int) return amount.toDouble();
    if (amount is String) {
      try {
        return double.parse(amount);
      } catch (e) {
                return 0.0;
      }
    }
    
    return 0.0;
  }
} 