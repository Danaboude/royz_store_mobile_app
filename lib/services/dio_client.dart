import 'package:dio/dio.dart';
 
class DioClient {
  static final Dio instance = Dio(
    BaseOptions(
      baseUrl: 'https://api.royzstore.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    ),
  );

  static void setToken(String? token) {
    if (token != null && token.isNotEmpty) {
      instance.options.headers['Authorization'] = 'Bearer $token';
          } else {
      instance.options.headers.remove('Authorization');
          }
  }
} 