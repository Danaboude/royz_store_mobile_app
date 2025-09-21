import 'package:dio/dio.dart';
import 'package:ecommerce_mobile/services/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthService {
  final Dio _dio;
  AuthService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  static const _tokenKey = 'user_token';
  static const _userKey = 'user_data';

  // Set or remove the Authorization header
  void setTokenHeader(String? token) {
    DioClient.setToken(token);
    if (token != null && token.isNotEmpty) {
      print('[AuthService] Authorization header set: Bearer $token');
    } else {
      print('[AuthService] Authorization header removed');
    }
  }

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    try {
      final data = identifier.contains('@')
          ? {'email': identifier, 'password': password}
          : {'phone': identifier, 'password': password};
      final response = await _dio.post('/auth/signin', data: data);
      // Save token and user data
      if (response.data != null && response.data['token'] != null) {
        print('[AuthService] Saving token: ${response.data['token']}');
        await saveToken(response.data['token']);
        setTokenHeader(response.data['token']);
        print(
          '[AuthService] Saving user data: ${json.encode(response.data['user'])}',
        );
        await saveUserData(response.data['user']);
      } else {
        print('[AuthService] No token found in response');
      }
      return response.data;
    } on DioException catch (e) {
      if (e.response != null &&
          e.response?.data != null &&
          e.response?.data['error'] != null) {
        throw Exception(e.response?.data['error']);
      }
      throw Exception('Login failed');
    }
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String address,
    String phone,
  ) async {
    final response = await _dio.post(
      '/auth/signup',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'address': address,
        'phone': phone,
      },
    );
    print(response.data);
    return response.data;
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (e) {
      // Ignore errors (e.g., 404) and always clear local data
    }
    print('[AuthService] Clearing token and user data');
    await clearToken();
    await clearUserData();
    setTokenHeader(null);
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      print('[AuthService] getCurrentUser response: ${response.data}');
      return response.data;
    } catch (e) {
      print('[AuthService] getCurrentUser error: ${e.toString()}');
      // Return null instead of crashing
      return null;
    }
  }

  // SharedPreferences helpers
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    print('[AuthService] Token saved to SharedPreferences');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    print(
      '[AuthService] Loaded token from SharedPreferences: ${token ?? "<null>"}',
    );

    if (token == null || token.isEmpty) {
      print('[AuthService] No valid token found, clearing header');
      setTokenHeader(null);
      return null;
    }

    setTokenHeader(token);
    return token;
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    print('[AuthService] Token cleared from SharedPreferences');
  }

  Future<void> saveUserData(Map<String, dynamic>? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user != null) {
      final jsonStr = json.encode(user);
      await prefs.setString(_userKey, jsonStr);
      print('[AuthService] User data saved to SharedPreferences: $jsonStr');
    }
  }

  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    print('[AuthService] User data cleared from SharedPreferences');
  }

  Future<String?> getUserDataRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final userRaw = prefs.getString(_userKey);
    print(
      '[AuthService] Loaded user data from SharedPreferences: ${userRaw ?? "<null>"}',
    );
    return userRaw;
  }
}
