import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/user_service.dart';

class ProfileImageViewModel extends ChangeNotifier {
  String? currentImageUrl;
  File? selectedImage;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  final UserService _userService = UserService();

  void loadCurrentProfileImage() async {
        isLoading = true;
    notifyListeners();
    try {
            final url = await _userService.getProfileImageUrl();
            currentImageUrl = url;
    } catch (e) {
            errorMessage = tr('profileImage.loadError');
    }
    isLoading = false;
    notifyListeners();
      }

  void setSelectedImage(File image) {
    selectedImage = image;
    errorMessage = null;
    successMessage = null;
    notifyListeners();
  }

  Future<void> uploadProfileImage() async {
    if (selectedImage == null) return;
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();
    try {
      final url = await _userService.uploadProfileImage(selectedImage!);
      currentImageUrl = url;
      selectedImage = null;
      successMessage = tr('profileImage.uploadSuccess');
    } catch (e) {
      errorMessage = tr('profileImage.uploadError');
    }
    isLoading = false;
    notifyListeners();
  }
} 