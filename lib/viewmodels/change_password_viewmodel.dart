import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/user_service.dart';

class ChangePasswordViewModel extends ChangeNotifier {
  String currentPassword = '';
  String newPassword = '';
  String confirmPassword = '';
  bool showCurrentPassword = false;
  bool showNewPassword = false;
  bool showConfirmPassword = false;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  final UserService _userService = UserService();

  void setCurrentPassword(String value) {
    currentPassword = value;
    errorMessage = null;
    notifyListeners();
  }

  void setNewPassword(String value) {
    newPassword = value;
    errorMessage = null;
    notifyListeners();
  }

  void setConfirmPassword(String value) {
    confirmPassword = value;
    errorMessage = null;
    notifyListeners();
  }

  void toggleShowCurrentPassword() {
    showCurrentPassword = !showCurrentPassword;
    notifyListeners();
  }

  void toggleShowNewPassword() {
    showNewPassword = !showNewPassword;
    notifyListeners();
  }

  void toggleShowConfirmPassword() {
    showConfirmPassword = !showConfirmPassword;
    notifyListeners();
  }

  Future<void> changePassword(BuildContext context) async {
    errorMessage = null;
    successMessage = null;
    if (currentPassword.trim().isEmpty) {
      errorMessage = tr('changePassword.currentPasswordRequired');
      notifyListeners();
      return;
    }
    if (newPassword.trim().isEmpty) {
      errorMessage = tr('changePassword.newPasswordRequired');
      notifyListeners();
      return;
    }
    if (newPassword.length < 6) {
      errorMessage = tr('changePassword.passwordTooShort');
      notifyListeners();
      return;
    }
    if (confirmPassword.trim().isEmpty) {
      errorMessage = tr('changePassword.confirmPasswordRequired');
      notifyListeners();
      return;
    }
    if (newPassword != confirmPassword) {
      errorMessage = tr('changePassword.passwordsNotMatch');
      notifyListeners();
      return;
    }
    isLoading = true;
    notifyListeners();
    try {
      await _userService.changePassword(currentPassword, newPassword);
      successMessage = tr('changePassword.passwordChanged');
      currentPassword = '';
      newPassword = '';
      confirmPassword = '';
    } catch (e) {
      errorMessage = tr('changePassword.error');
    }
    isLoading = false;
    notifyListeners();
  }
} 