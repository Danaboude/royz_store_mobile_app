import 'dart:io';
import 'package:dio/dio.dart';
import 'package:ecommerce_mobile/services/dio_client.dart';
import 'package:ecommerce_mobile/services/auth_service.dart';
import 'dart:convert';
import '../models/checkout_models.dart';

class UserService {
  final Dio _dio = DioClient.instance;
  final AuthService _authService = AuthService();

  Future<String?> getProfileImageUrl() async {
        try {
      // Get user ID from AuthService's saved user data
            final userRaw = await _authService.getUserDataRaw();
            if (userRaw == null) {
                throw Exception('User not logged in');
      }
      
      final user = json.decode(userRaw);
            final userId = user['id'] ?? user['user_id'];
            if (userId == null) {
                throw Exception('User ID not found');
      }
      
            final response = await _dio.get('/users/$userId');
                  final profileImage = response.data['profile_image'] as String?;
            return profileImage;
    } catch (e) {
                  if (e is DioException) {
                                      }
      throw Exception('Failed to load profile image: $e');
    }
  }

  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      // Get user ID from AuthService's saved user data
      final userRaw = await _authService.getUserDataRaw();
      if (userRaw == null) throw Exception('User not logged in');
      final user = json.decode(userRaw);
      final userId = user['id'] ?? user['user_id'];
      if (userId == null) throw Exception('User ID not found');
      final formData = FormData.fromMap({
        'profile_image': await MultipartFile.fromFile(imageFile.path),
      });
      final response = await _dio.put('/users/$userId', data: formData);
      // The backend returns profile_image_url
      return response.data['profile_image_url'] as String?;
    } catch (e) {
            throw Exception('Failed to upload profile image');
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      // Get user ID from AuthService's saved user data
      final userRaw = await _authService.getUserDataRaw();
      if (userRaw == null) throw Exception('User not logged in');
      final user = json.decode(userRaw);
      final userId = user['id'] ?? user['user_id'];
      if (userId == null) throw Exception('User ID not found');
      await _dio.put('/users/$userId/password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } catch (e) {
            throw Exception('Failed to change password');
    }
  }

  Future<List<AddressModel>> getDeliveryAddresses() async {
    try {
      final response = await _dio.get('/delivery-addresses');
      final data = response.data as List;
      return data.map((e) => AddressModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load delivery addresses');
    }
  }

  Future<Map<String, dynamic>?> createDeliveryAddress(Map<String, dynamic> addressData) async {
    try {
      final response = await _dio.post('/delivery-addresses', data: addressData);
      return response.data as Map<String, dynamic>;
    } catch (e) {
            throw Exception('Failed to create delivery address');
    }
  }
} 