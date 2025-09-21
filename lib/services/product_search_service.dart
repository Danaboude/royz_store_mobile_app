import 'package:dio/dio.dart';
import '../models/product.dart';
import 'dio_client.dart';

/// Service for searching products via API.
class ProductSearchService {
  final Dio _dio;

  ProductSearchService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  /// Searches for products matching the [query].
  /// Returns a list of [Product] or throws an exception on error.
  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        '/products/search',
        queryParameters: {'q': query},
      );
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((json) => Product.fromJson(json))
            .toList();
      } else if (response.statusCode == 200 && response.data['products'] is List) {
        // In case the API wraps products in a 'products' key
        return (response.data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (e) {
      // Optionally log error
      throw Exception('Failed to search products: $e');
    }
  }
} 