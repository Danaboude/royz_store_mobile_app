import 'package:dio/dio.dart';
import '../models/review.dart';
import 'dio_client.dart';

class ReviewService {
  final Dio _dio;
  ReviewService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<List<Review>> fetchReviews(int productId) async {
    final response = await _dio.get('/reviews', queryParameters: {'product_id': productId});
    if (response.statusCode == 200 && response.data != null) {
      final List<dynamic> data = response.data is List ? response.data : response.data['data'];
      return data.map((item) => Review.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load reviews');
    }
  }

  Future<void> submitReview({
    required int productId,
    required int rating,
    required String comment,
    String? token,
  }) async {
    final headers = <String, dynamic>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    final response = await _dio.post(
      '/reviews',
      data: {
        'product_id': productId,
        'rating': rating,
        'comment': comment,
      },
      options: Options(headers: headers),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.data['error'] ?? 'Failed to submit review');
    }
  }
} 