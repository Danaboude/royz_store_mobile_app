import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  static const String baseUrl = 'https://api.royzstore.com'; // Backend runs on port 5000
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
 
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors for authentication
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {

        
        // Add auth token if available
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        } else {
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('[API SERVICE] Response received:');
        print('[API SERVICE] Status: ${response.statusCode}');
        print('[API SERVICE] URL: ${response.requestOptions.uri}');
        print('[API SERVICE] Response data: ${response.data}');
        handler.next(response);
      },
      onError: (error, handler) {
    
        
        // Handle common errors
        if (error.response?.statusCode == 401) {
        } else if (error.response?.statusCode == 403) {
  
        }
        handler.next(error);
      },
    ));
    
    _isInitialized = true;
    print('[API SERVICE] API service initialized successfully');
  }

  // Generic GET request
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    await initialize(); // Ensure initialization
    
    print('[API SERVICE] Making GET request to: $path');
    print('[API SERVICE] Query parameters: $queryParameters');
    
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      print('[API SERVICE] GET request successful');
      return response;
    } on DioException catch (e) {
      print('[API SERVICE] GET request failed with DioException');
      throw _handleDioError(e);
    } catch (e) {
      print('[API SERVICE] GET request failed with general exception: $e');
      throw Exception('Request failed: $e');
    }
  }

  // GET request to root endpoint (outside /api prefix)
  Future<Response> getRoot(String path, {Map<String, dynamic>? queryParameters}) async {
    await initialize(); // Ensure initialization
    
    print('[API SERVICE] Making GET request to root endpoint: $path');
    print('[API SERVICE] Query parameters: $queryParameters');
    
    try {
      // Create a temporary Dio instance for root requests
      final rootDio = Dio(BaseOptions(
        baseUrl: 'http://10.0.2.2:5000',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ));
      
      // Add auth token if available
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        rootDio.options.headers['Authorization'] = 'Bearer $token';
      }
      
      final response = await rootDio.get(path, queryParameters: queryParameters);
      print('[API SERVICE] Root GET request successful');
      return response;
    } on DioException catch (e) {
      print('[API SERVICE] Root GET request failed with DioException');
      throw _handleDioError(e);
    } catch (e) {
      print('[API SERVICE] Root GET request failed with general exception: $e');
      throw Exception('Request failed: $e');
    }
  }

  // Generic POST request
  Future<Response> post(String path, {dynamic data}) async {
    await initialize(); // Ensure initialization
    
    print('[API SERVICE] Making POST request to: $path');
    print('[API SERVICE] Request data: $data');
    
    try {
      final response = await _dio.post(path, data: data);
      print('[API SERVICE] POST request successful');
      return response;
    } on DioException catch (e) {
      print('[API SERVICE] POST request failed with DioException');
      throw _handleDioError(e);
    } catch (e) {
      print('[API SERVICE] POST request failed with general exception: $e');
      throw Exception('Request failed: $e');
    }
  }

  // Generic PUT request
  Future<Response> put(String path, {dynamic data}) async {
    await initialize(); // Ensure initialization
    
    print('[API SERVICE] Making PUT request to: $path');
    print('[API SERVICE] Request data: $data');
    
    try {
      final response = await _dio.put(path, data: data);
      print('[API SERVICE] PUT request successful');
      return response;
    } on DioException catch (e) {
      print('[API SERVICE] PUT request failed with DioException');
      throw _handleDioError(e);
    } catch (e) {
      print('[API SERVICE] PUT request failed with general exception: $e');
      throw Exception('Request failed: $e');
    }
  }

  // Generic DELETE request
  Future<Response> delete(String path) async {
    await initialize(); // Ensure initialization
    
    print('[API SERVICE] Making DELETE request to: $path');
    
    try {
      final response = await _dio.delete(path);
      print('[API SERVICE] DELETE request successful');
      return response;
    } on DioException catch (e) {
      print('[API SERVICE] DELETE request failed with DioException');
      throw _handleDioError(e);
    } catch (e) {
      print('[API SERVICE] DELETE request failed with general exception: $e');
      throw Exception('Request failed: $e');
    }
  }

  // Handle Dio errors
  Exception _handleDioError(DioException error) {
    print('[API SERVICE] Handling DioException:');
    print('[API SERVICE] Error type: ${error.type}');
    print('[API SERVICE] Error message: ${error.message}');
    print('[API SERVICE] Error response: ${error.response?.data}');
    print('[API SERVICE] Error status: ${error.response?.statusCode}');
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        print('[API SERVICE] Timeout error');
        return Exception('Connection timeout. Please check your internet connection.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? 'Server error occurred';
        print('[API SERVICE] Bad response error: $statusCode - $message');
        return Exception('Error $statusCode: $message');
      case DioExceptionType.cancel:
        print('[API SERVICE] Request cancelled');
        return Exception('Request was cancelled');
      case DioExceptionType.connectionError:
        print('[API SERVICE] Connection error');
        return Exception('No internet connection. Please check your network.');
      default:
        print('[API SERVICE] Unexpected error');
        return Exception('An unexpected error occurred: ${error.message}');
    }
  }

  // Set auth token
  Future<void> setAuthToken(String token) async {
    print('[API SERVICE] Setting auth token: ${token.substring(0, 20)}...');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    print('[API SERVICE] Auth token saved to storage');
  }

  // Clear auth token
  Future<void> clearAuthToken() async {
    print('[API SERVICE] Clearing auth token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    print('[API SERVICE] Auth token cleared from storage');
  }
} 