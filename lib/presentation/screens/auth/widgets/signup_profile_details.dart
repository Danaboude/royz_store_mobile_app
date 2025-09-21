import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';

class SignupProfileDetails extends StatefulWidget {
  final TextEditingController fullNameEnController;
  final TextEditingController fullNameArController;
  final TextEditingController emailController;
  final TextEditingController phoneController;

  final TextEditingController addressController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final String selectedVendorType;
  final Function(String) onVendorTypeChanged;
  final VoidCallback onNext;
  final String? imagePreview;
  final VoidCallback onImageSelect;

  const SignupProfileDetails({
    super.key,
    required this.addressController,
    required this.fullNameEnController,
    required this.fullNameArController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.selectedVendorType,
    required this.onVendorTypeChanged,
    required this.onNext,
    this.imagePreview,
    required this.onImageSelect,
  });

  @override
  State<SignupProfileDetails> createState() => _SignupProfileDetailsState();
}

class _SignupProfileDetailsState extends State<SignupProfileDetails> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isCheckingEmail = false;
  String? _emailError;

  // Check if email exists in backend
  Future<bool> _checkEmailExists(String email) async {
    try {
      setState(() {
        _isCheckingEmail = true;
        _emailError = null;
      });

      final apiService = ApiService();
      final response = await apiService.post(
        '/auth/check-email',
        data: {'email': email},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final exists = data['exists'] ?? false;

        if (exists) {
          setState(() {
            _emailError = 'vendorSignup.errors.emailExists'.tr();
          });
          return true; // Email exists
        } else {
          setState(() {
            _emailError = null;
          });
          return false; // Email doesn't exist
        }
      } else {
        setState(() {
          _emailError = 'vendorSignup.errors.emailCheckFailed'.tr();
        });
        return false;
      }
    } catch (e) {
      setState(() {
        _emailError = 'vendorSignup.errors.emailCheckFailed'.tr();
      });
      return false;
    } finally {
      setState(() {
        _isCheckingEmail = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = context.locale.languageCode == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 32 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Image Upload
          //  _buildProfileImageSection(),
            SizedBox(height: isTablet ? 32 : 24),

            // Form Fields
            _buildFormFields(isRTL, isTablet),
            SizedBox(height: isTablet ? 32 : 24),

            // Next Button
            _buildNextButton(isTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImageSection() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primary, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipOval(
                child: widget.imagePreview != null
                    ? Image.network(
                        widget.imagePreview!,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 120,
                            height: 120,
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.person,
                              size: 60,
                              color: AppTheme.primary,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 120,
                        height: 120,
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: AppTheme.primary,
                        ),
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: widget.onImageSelect,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Upload Profile Image',
          style: TextStyle(
            fontSize: 16,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields(bool isRTL, bool isTablet) {
    return Column(
      children: [
        _buildTextField(
          controller: widget.fullNameEnController,
          label: 'vendorSignup.fullNameEn'.tr(),
          placeholder: 'vendorSignup.fullNameEnPlaceholder'.tr(),
          icon: Icons.person_outline,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'vendorSignup.errors.fullNameEn'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: 20),
        _buildTextField(
          controller: widget.fullNameArController,
          label: 'vendorSignup.fullNameAr'.tr(),
          placeholder: 'vendorSignup.fullNameArPlaceholder'.tr(),
          icon: Icons.person_outline,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'vendorSignup.errors.fullNameAr'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: 20),
        _buildTextField(
          controller: widget.emailController,
          label: 'auth.email'.tr(),
          placeholder: 'auth.emailHint'.tr(),
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'vendorSignup.errors.email'.tr();
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'vendorSignup.errors.emailFormat'.tr();
            }
            return null;
          },
          asyncValidator: (value) async {
            if (value == null || value.isEmpty) {
              return null;
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return null;
            }

            // Check if email exists in backend
            final emailExists = await _checkEmailExists(value);
            if (emailExists) {
              return _emailError;
            }

            return null;
          },
        ),
        SizedBox(height: 20),
        _buildTextField(
          controller: widget.phoneController,
          label: 'auth.phone'.tr(),
          placeholder: 'auth.phoneHint'.tr(),
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'vendorSignup.errors.phone'.tr();
            }
            if (!RegExp(r'^\+9639\d{8}$').hasMatch(value)) {
              return 'vendorSignup.errors.phoneFormat'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: 20),
        _buildVendorTypeSection(),
        SizedBox(height: 20),
        _buildPasswordField(
          controller: widget.passwordController,
          label: 'auth.password'.tr(),
          placeholder: 'auth.passwordHint'.tr(),
          obscureText: _obscurePassword,
          onToggleVisibility: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'vendorSignup.errors.password'.tr();
            }
            if (value.length < 6) {
              return 'vendorSignup.errors.passwordLength'.tr();
            }
            return null;
          },
        ),
        SizedBox(height: 20),
        _buildPasswordField(
          controller: widget.confirmPasswordController,
          label: 'vendorSignup.confirmPassword'.tr(),
          placeholder: 'vendorSignup.confirmPasswordPlaceholder'.tr(),
          obscureText: _obscureConfirmPassword,
          onToggleVisibility: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'vendorSignup.errors.confirmPassword'.tr();
            }
            if (value != widget.passwordController.text) {
              return 'vendorSignup.errors.passwordsNotMatch'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Future<String?> Function(String?)? asyncValidator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(icon, color: AppTheme.primary),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.error, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(Icons.lock_outlined, color: AppTheme.primary),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.primary,
              ),
              onPressed: onToggleVisibility,
            ),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.error, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildVendorTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'vendorSignup.vendorType'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              _buildVendorTypeOption(
                'seller',
                'vendorSignup.vendorTypes.seller'.tr(),
              ),
              SizedBox(height: 12),
              _buildVendorTypeOption(
                'realEstate',
                'vendorSignup.vendorTypes.realEstate'.tr(),
              ),
              SizedBox(height: 12),
              _buildVendorTypeOption(
                'factoryOwner',
                'vendorSignup.vendorTypes.factoryOwner'.tr(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVendorTypeOption(String type, String label) {
    final isSelected = widget.selectedVendorType == type;

    return GestureDetector(
      onTap: () => widget.onVendorTypeChanged(type),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppTheme.primary : Colors.grey[300],
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextButton(bool isTablet) {
    Future<void> storeData() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('name', widget.fullNameArController.text);
      await prefs.setString('email', widget.emailController.text);
      await prefs.setString('password', widget.passwordController.text);
      await prefs.setString('phone', widget.phoneController.text);
      await prefs.setString('address', widget.addressController.text);
      await prefs.setString('vendor_type_id', widget.selectedVendorType);

      int roleId = widget.selectedVendorType == "1"
          ? 3
          : widget.selectedVendorType == "2"
          ? 4
          : 5;
      await prefs.setInt('roleId', roleId);
    }

    return SizedBox(
      width: double.infinity,
      height: isTablet ? 56 : 50,
      child: ElevatedButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            widget.onNext();
            storeData();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.black.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'common.next'.tr(),
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, size: isTablet ? 20 : 18),
          ],
        ),
      ),
    );
  }
}
