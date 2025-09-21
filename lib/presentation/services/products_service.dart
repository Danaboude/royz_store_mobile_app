import '../../core/services/api_service.dart';
import '../../core/models/product_model.dart';

class ProductsService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getVendorProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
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
      
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      
      if (status != null && status.isNotEmpty && status != 'all') {
        queryParams['status'] = status;
      }
    

      final response = await _apiService.get('/vendor/vendor-products', queryParameters: queryParams);
            final data = response.data;
      
            if (data['success'] == true && data['data'] != null) {
        final responseData = data['data'] as Map<String, dynamic>;
        final productsData = responseData['products'] as List<dynamic>? ?? [];
                // Extract pagination data from the API response
        final total = responseData['total'] ?? productsData.length;
        final currentPage = page;
        final totalPages = (total / limit).ceil();
        
        return {
          'products': productsData,
          'total': total,
          'page': currentPage,
          'pageSize': limit,
          'totalPages': totalPages,
          'pagination': {
            'total': total,
            'page': currentPage,
            'totalPages': totalPages,
          },
        };
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch products');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVendorProductById(String productId) async {
    try {
      final response = await _apiService.get('/vendor/products/$productId');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch product details');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createVendorProduct(Map<String, dynamic> productData) async {
    try {
      final response = await _apiService.post('/vendor/products', data: productData);
      final data = response.data;
      
      if (data['success'] == true) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to create product');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateVendorProduct(String productId, Map<String, dynamic> productData) async {
    try {
      final response = await _apiService.put('/vendor/products/$productId', data: productData);
      final data = response.data;
      
      if (data['success'] == true) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to update product');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteVendorProduct(String productId) async {
    try {
      final response = await _apiService.delete('/vendor/products/$productId');
      final data = response.data;
      
      if (data['success'] == true) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to delete product');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> restoreVendorProduct(String productId) async {
    try {
      final response = await _apiService.post('/vendor/products/$productId/restore');
      final data = response.data;
      
      if (data['success'] == true) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to restore product');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> toggleProductStatus(String productId, String status) async {
    try {
      final response = await _apiService.put('/vendor/products/$productId/status', data: {
        'status': status,
      });
      final data = response.data;
      
      if (data['success'] == true) {
        return data;
      }
      
      throw Exception(data['message'] ?? 'Failed to update product status');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> exportVendorProducts({
    String? search,
    String? category,
    String? status,
    String format = 'excel',
  }) async {
    try {
      // Note: Export functionality is not yet implemented on the backend
      // For now, we'll throw a descriptive error
      throw Exception('Export functionality is not yet implemented. Please contact support.');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVendorProductCategories() async {
    try {
      final response = await _apiService.get('/categories');
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      }
      
      throw Exception(data['message'] ?? 'Failed to fetch product categories');
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVendorProductSummary() async {
    try {
      // Since there's no dedicated summary endpoint, we'll calculate it from the products list
      final products = await getVendorProducts(page: 1, limit: 1000);
      final productsList = products['products'] as List<dynamic>;
      
      double totalValue = 0;
      int totalStock = 0;
      int activeProducts = 0;
      int inactiveProducts = 0;

      for (final product in productsList) {
        final price = (product['price'] as num?)?.toDouble() ?? 0.0;
        final stock = (product['stock'] as num?)?.toInt() ?? 0;
        final status = product['status'] as String? ?? 'inactive';
        
        totalValue += price * stock;
        totalStock += stock;
        if (status == 'active') {
          activeProducts++;
        } else {
          inactiveProducts++;
        }
      }

      return {
        'totalProducts': productsList.length,
        'totalValue': totalValue,
        'totalStock': totalStock,
        'activeProducts': activeProducts,
        'inactiveProducts': inactiveProducts,
      };
    } catch (e) {
      if (e.toString().contains('401')) {
        throw Exception('Authentication failed. Please log in again.');
      }
      rethrow;
    }
  }

  // Helper method to get products as a simple list
  Future<List<ProductModel>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? status,
  }) async {
    final result = await getVendorProducts(
      page: page,
      limit: limit,
      search: search,
      category: category,
      status: status,
    );
    final productsData = result['products'] as List<dynamic>;
    return productsData.map((productData) => ProductModel.fromJson(productData as Map<String, dynamic>)).toList();
  }

  // Helper method to calculate summary statistics
  Map<String, dynamic> calculateSummary(List<ProductModel> products) {
    double totalValue = 0;
    int totalStock = 0;
    int activeProducts = 0;
    int inactiveProducts = 0;

    for (final product in products) {
      totalValue += product.price * product.stock;
      totalStock += product.stock;
      if (product.status == 'active') {
        activeProducts++;
      } else {
        inactiveProducts++;
      }
    }

    return {
      'totalProducts': products.length,
      'totalValue': totalValue,
      'totalStock': totalStock,
      'activeProducts': activeProducts,
      'inactiveProducts': inactiveProducts,
    };
  }
}