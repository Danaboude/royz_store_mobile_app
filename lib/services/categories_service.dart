import 'package:dio/dio.dart';
import '../models/product.dart';
import 'dio_client.dart';

class CategoriesService {
  final Dio _dio = DioClient.instance;

  Future<Map<String, dynamic>> fetchProductsWithPagination({
    int page = 1,
    int limit = 16,
    String? searchQuery,
    String? orderBy,
    int? categoryId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }

      if (orderBy != null && orderBy.isNotEmpty) {
        queryParams['order_by'] = orderBy;
      }

      String endpoint = '/products';
      if (categoryId != null) {
        endpoint = '/products/category/$categoryId';
              } else {
              }

                  final response = await _dio.get(endpoint, queryParameters: queryParams);
      
                  if (response.statusCode == 200) {
        final data = response.data;
        List<Product> products = [];
        int total = 0;
        int currentPage = page;
        int currentLimit = limit;
        bool hasMore = false;

        if (data is Map<String, dynamic> && data.containsKey('products')) {
          // General products endpoint format
                    products = (data['products'] as List).map((json) => Product.fromJson(json)).toList();
          total = data['total'] ?? 0;
          currentPage = data['page'] ?? page;
          currentLimit = data['limit'] ?? limit;
          hasMore = _calculateHasMore(total: total, currentPage: currentPage, limit: currentLimit, productsCount: products.length);
        } else if (data is List) {
          // Category-specific endpoint format (direct array)
                    products = data.map((json) => Product.fromJson(json)).toList();
          total = products.length; // Assume all products are returned for category endpoints
          currentPage = page;
          currentLimit = limit;
          hasMore = false; // Category endpoints typically return all products
        } else {
                    throw Exception('Unexpected response format');
        }

                        return {
          'products': products,
          'total': total,
          'page': currentPage,
          'limit': currentLimit,
          'hasMore': hasMore,
        };
      } else {
                throw Exception('Failed to fetch products: ${response.statusCode}');
      }
    } catch (e) {
            rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    try {
            final response = await _dio.get('/categories');
      
                  if (response.statusCode == 200) {
        final data = response.data;
        List<Map<String, dynamic>> categories;
        
        if (data is Map<String, dynamic> && data.containsKey('data')) {
                    final categoriesData = data['data'] as List;
          categories = List<Map<String, dynamic>>.from(categoriesData);
        } else if (data is List) {
                    categories = List<Map<String, dynamic>>.from(data);
        } else if (data is Map<String, dynamic>) {
                    categories = [data];
        } else {
                    throw Exception('Unexpected categories response');
        }
        
                return categories;
      } else {
                throw Exception('Failed to load categories');
      }
    } catch (e) {
            throw Exception('Error loading categories');
    }
  }

  bool _calculateHasMore({
    required int total,
    required int currentPage,
    required int limit,
    required int productsCount,
  }) {
    
    // If we received fewer products than the limit, we're at the end
    if (productsCount < limit) {
      return false;
    }
    
    // If total products loaded so far is less than total available, there are more
    final int totalLoaded = currentPage * limit;
    final bool hasMore = totalLoaded < total;
    
        return hasMore;
  }
} 