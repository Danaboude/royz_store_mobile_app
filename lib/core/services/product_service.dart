import 'dart:io';
import 'package:dio/dio.dart';
import '../models/product_model.dart';
import '../models/product_media_model.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();

  // Get vendor products with pagination and search
  Future<Map<String, dynamic>> getVendorProducts({
    int page = 1,
    int limit = 20,
    String search = '',
  }) async {
    try {
      final response = await _apiService.get('/vendor/vendor-products', queryParameters: {
        'page': page,
        'limit': limit,
        'search': search,
      });

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch products');
      }
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  // Add new product
  Future<ProductModel> addVendorProduct(ProductModel product) async {
    try {
      final productData = product.toJson();
                                    final response = await _apiService.post('/vendor/products', data: productData);

      if (response.data['success'] == true) {
        return ProductModel.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to add product');
      }
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  // Edit vendor product
  Future<ProductModel> editVendorProduct(int productId, ProductModel product) async {
    try {
                  final response = await _apiService.put('/vendor/products/$productId', data: product.toJson());

            if (response.data['success'] == true) {
        // The backend returns only the updated fields, so we need to merge with the original product
        final updatedData = response.data['data'] as Map<String, dynamic>;
                // Create a merged product by updating the original product with the response data
        final mergedProduct = product.copyWith(
          name: updatedData['name'] ?? product.name,
          description: updatedData['description'] ?? product.description,
          price: _parsePrice(updatedData['price']) ?? product.price,
          stock: updatedData['stock'] ?? product.stock,
          categoryId: updatedData['category_id'] ?? product.categoryId,
          updatedAt: DateTime.now(),
        );
        
                return mergedProduct;
      } else {
                throw Exception(response.data['message'] ?? 'Failed to update product');
      }
    } catch (e) {
                  throw Exception('Failed to update product: $e');
    }
  }

  // Helper method to safely parse price from various formats
  static double? _parsePrice(dynamic price) {
    if (price == null) return null;
    
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) {
      try {
        return double.parse(price);
      } catch (e) {
                return null;
      }
    }
    
    return null;
  }

  // Delete vendor product
  Future<void> deleteVendorProduct(int productId) async {
    try {
      final response = await _apiService.delete('/vendor/products/$productId');

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? 'Failed to delete product');
      }
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  // Upload product media
  Future<Map<String, dynamic>> uploadVendorProductMedia(int productId, File file) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
      });

      final response = await _apiService.post('/vendor/products/$productId/media', data: formData);

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to upload media');
      }
    } catch (e) {
      throw Exception('Failed to upload media: $e');
    }
  }

  // Upload media without product (for new products)
  Future<List<ProductMediaModel>> uploadMediaWithoutProduct(List<File> files) async {
    try {
      final formData = FormData();
      for (int i = 0; i < files.length; i++) {
        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(files[i].path),
        ));
      }

      final response = await _apiService.post('/vendor/media/upload', data: formData);

      if (response.data['success'] == true) {
        final List<dynamic> mediaList = response.data['data'];
        return mediaList.map((media) => ProductMediaModel.fromJson(media)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to upload media');
      }
    } catch (e) {
      throw Exception('Failed to upload media: $e');
    }
  }

  // Create product with media
  Future<ProductModel> createProductWithMedia(ProductModel product, List<ProductMediaModel> media) async {
    try {
      final productData = product.toJson();
      final mediaData = media.map((m) => m.toJson()).toList();
      
      final requestData = {
        ...productData,
        'media': mediaData,
      };

      final response = await _apiService.post('/vendor/products/with-media', data: requestData);

      if (response.data['success'] == true) {
        return ProductModel.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create product with media');
      }
    } catch (e) {
      throw Exception('Failed to create product with media: $e');
    }
  }

  // Update product with media
  Future<ProductModel> updateProductWithMedia(int productId, ProductModel product, List<ProductMediaModel> media) async {
    try {
      final productData = product.toJson();
      final mediaData = media.map((m) => m.toJson()).toList();
      
      final requestData = {
        ...productData,
        'media': mediaData,
      };

      final response = await _apiService.put('/vendor/products/$productId/with-media', data: requestData);

      if (response.data['success'] == true) {
        return ProductModel.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to update product with media');
      }
    } catch (e) {
      throw Exception('Failed to update product with media: $e');
    }
  }

  // Get product media
  Future<List<Map<String, dynamic>>> getProductMedia(int productId) async {
    try {
      final response = await _apiService.get('/product-media/products/$productId/media');

      if (response.data['success'] == true) {
        final List<dynamic> mediaList = response.data['data'] ?? [];
        return mediaList.map((item) => Map<String, dynamic>.from(item)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch product media');
      }
    } catch (e) {
      throw Exception('Failed to fetch product media: $e');
    }
  }

  // Delete product media
  Future<void> deleteProductMedia(int mediaId) async {
    try {
      final response = await _apiService.delete('/product-media/media/$mediaId');

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? 'Failed to delete media');
      }
    } catch (e) {
      throw Exception('Failed to delete media: $e');
    }
  }

  // Get categories
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await _apiService.get('/categories');

      // Categories API returns data directly in 'data' field without 'success' field
      final List<dynamic> categoriesList = response.data['data'] ?? [];
      return categoriesList.map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  // Import products from file
  Future<Map<String, dynamic>> importVendorProducts(File file) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
      });

      final response = await _apiService.post('/vendor/products/import', data: formData);

      if (response.data['success'] == true) {
        return response.data;
      } else {
        throw Exception(response.data['message'] ?? 'Failed to import products');
      }
    } catch (e) {
      throw Exception('Failed to import products: $e');
    }
  }

  // Export products
  Future<List<int>> exportVendorProducts() async {
    try {
      // Note: Export functionality is not yet implemented on the backend
      // For now, we'll throw a descriptive error
      throw Exception('Export functionality is not yet implemented. Please contact support.');
    } catch (e) {
      throw Exception('Failed to export products: $e');
    }
  }
} 