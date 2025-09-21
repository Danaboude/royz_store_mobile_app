import 'package:dio/dio.dart';
import '../models/product.dart';
import '../models/product_media.dart';
import 'dio_client.dart';

class ProductDetailsService {
  final Dio _dio;
  ProductDetailsService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<Product> fetchProductDetails(int productId) async {
    try {
      final response = await _dio.get('/products/$productId');
      if (response.statusCode == 200 && response.data != null) {
        return Product.fromJson(response.data);
      } else {
        throw Exception('Failed to load product details');
      }
    } catch (e) {
      throw Exception('Error fetching product details: $e');
    }
  }

  Future<List<ProductMedia>> fetchProductMedia(int productId) async {
    try {
      final response = await _dio.get('/product-media/products/$productId/media');
            if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data['data'];
        final mediaList = data.map((item) => ProductMedia.fromJson(item)).toList();
                return mediaList;
      } else {
                throw Exception('Failed to load product media');
      }
    } catch (e) {
            throw Exception('Error fetching product media: $e');
    }
  }
} 