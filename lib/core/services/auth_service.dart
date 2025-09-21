import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService;
  
  AuthService({ApiService? apiService}) : _apiService = apiService ?? ApiService() {
    // Initialize the API service when AuthService is created
    _apiService.initialize();
  }

  static const String _tokenKey = 'user_token';
  static const String _userKey = 'vendor_user_data';

  // Login method
  Future<Map<String, dynamic>> login(String email, String password) async {
    print('[AUTH] Starting login for email: $email');
    print('[AUTH] API URL: http://10.0.2.2:5000/api/auth/signin');
    
    try {
      final response = await _apiService.post('/auth/signin', data: {
        'email': email,
        'password': password,
      });
      
      print('[AUTH] Response received: ${response.statusCode}');
      print('[AUTH] Response data: ${response.data.toString()}');

      final responseData = response.data as Map<String, dynamic>;
      
      // Check if login was successful (backend returns token directly)
      if (responseData['token'] != null) {
        final token = responseData['token'];
        final user = responseData['user'];
        
        print('[AUTH] Token received: ${token != null ? 'YES' : 'NO'}');
        print('[AUTH] User data received: ${user != null ? 'YES' : 'NO'}');
        
        if (token != null) {
          await saveToken(token);
          await saveUserData(user);
          print('[AUTH] Token and user data saved successfully');
        }
      } else {
        print('[AUTH] Login failed - message: ${responseData['message'] ?? 'Unknown error'}');
      }

      return responseData;
    } catch (e) {
      print('[AUTH] Login error: $e');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Signup method
  Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String businessName,
    required String businessType,
  }) async {
    try {
      final response = await _apiService.post('/auth/signup', data: {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'businessName': businessName,
        'businessType': businessType,
        'roleId': 3, // Vendor role
      });

      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Signup failed: ${e.toString()}');
    }
  }

  // Auto login after signup
  Future<Map<String, dynamic>> signupAndLogin({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required String businessName,
    required String businessType,
  }) async {
    try {
      // First, perform signup
      final signupResponse = await signup(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        businessName: businessName,
        businessType: businessType,
      );

      // Check if signup was successful (backend returns user_id on success)
      if (signupResponse['user_id'] != null) {
        // Then automatically login
        final loginResponse = await login(email, password);
        return loginResponse;
      } else {
        throw Exception('Signup failed');
      }
    } catch (e) {
      throw Exception('Signup and login failed: ${e.toString()}');
    }
  }

  // Logout method
  Future<void> logout() async {
    try {
      await _apiService.post('/auth/logout');
    } catch (e) {
      // Ignore errors and always clear local data
    }
    
    await clearToken();
    await clearUserData();
  }

  // Get current user
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final response = await _apiService.get('/auth/me');
      final responseData = response.data as Map<String, dynamic>;
      return responseData['data'];
    } catch (e) {
      return null;
    }
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // SharedPreferences helpers
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<void> saveUserData(Map<String, dynamic>? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user != null) {
      final jsonStr = json.encode(user);
      await prefs.setString(_userKey, jsonStr);
    }
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userRaw = prefs.getString(_userKey);
    print(userRaw);
    if (userRaw != null) {
      return json.decode(userRaw);
    }
    return null;
  }

  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
} 