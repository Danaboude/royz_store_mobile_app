import 'package:dio/dio.dart';
import '../models/product.dart';
import 'dio_client.dart';

class FavoriteService {
  final Dio _dio = DioClient.instance;

  Future<List<int>> fetchFavoriteIds() async {
    final response = await _dio.get('/favorites');
    return (response.data as List).map((id) => id as int).toList();
  }

  Future<List<Product>> fetchFavoriteProducts() async {
    final response = await _dio.get('/favorites/products');
    return (response.data as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }

  Future<bool> addFavorite(int productId) async {
    try {
      final response = await _dio.post('/favorites', data: {'product_id': productId});
            return response.data != null && response.data['success'] == true;
    } catch (e) {
            return false;
    }
  }

  Future<bool> removeFavorite(int productId) async {
    try {
      final response = await _dio.delete('/favorites/$productId');
            return response.data != null && response.data['success'] == true;
    } catch (e) {
            return false;
    }
  }
} 