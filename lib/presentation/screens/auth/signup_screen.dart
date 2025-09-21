import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;

import '../../../core/theme/app_theme.dart';
import 'widgets/signup_progress_bar.dart';
import 'widgets/signup_terms_policy.dart';
import 'widgets/signup_packages.dart';
import 'widgets/signup_verification.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameEnController = TextEditingController();
  final _fullNameArController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _addressController = TextEditingController();

  // New vendor details controllers
  final _ownerNameController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _taxNumberController = TextEditingController();
  final _commercialRegistrationNumberController = TextEditingController();

  bool _isLoading = false;
  int _currentStage = 0;
  String _selectedVendorType = 'seller';
  File? _profileImage;

  // New file holders
  File? _identityDoc;
  File? _specialLicenseDoc;
  File? _commercialRegistrationDoc;
  File? _taxRegistrationDoc;
  File? _signatureAuthorizationDoc;
  File? _leaseOrOwnershipDoc;

  final List<String> _stages = [
    'vendorSignup.stages.profileDetails'.tr(),
    'vendorSignup.stages.privacyPolicy'.tr(),
    'vendorSignup.stages.data'.tr(),
    'vendorSignup.stages.review'.tr(),
  ];

  @override
  void dispose() {
    _fullNameEnController.dispose();
    _fullNameArController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _addressController.dispose();
    _ownerNameController.dispose();
    _identityNumberController.dispose();
    _taxNumberController.dispose();
    _commercialRegistrationNumberController.dispose();
    super.dispose();
  }

  void _nextStage() {
    if (_currentStage < _stages.length - 1) {
      setState(() {
        _currentStage++;
      });
    }
  }

  void _onProfileDetailsNext() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('name', _fullNameEnController.text);
      await prefs.setString('email', _emailController.text);
      await prefs.setString('phone', _phoneController.text);
      await prefs.setString('password', _passwordController.text);
      await prefs.setString('address', _addressController.text);
      await prefs.setString('vendor_type', _selectedVendorType);
      await prefs.setInt(
        'vendor_type_id',
        _getVendorTypeId(_selectedVendorType),
      );
      await prefs.setInt('roleId', _getRoleId(_selectedVendorType));

      await prefs.setString('owner_name', _ownerNameController.text);
      await prefs.setString('identity_number', _identityNumberController.text);
      await prefs.setString('tax_number', _taxNumberController.text);
      await prefs.setString(
        'commercial_registration_number',
        _commercialRegistrationNumberController.text,
      );

      if (_profileImage != null) {
        await prefs.setString('profileImage_path', _profileImage!.path);
      }
      if (_identityDoc != null) {
        await prefs.setString('identity_doc_path', _identityDoc!.path);
      }
      if (_specialLicenseDoc != null) {
        await prefs.setString(
          'special_license_doc_path',
          _specialLicenseDoc!.path,
        );
      }
      if (_commercialRegistrationDoc != null) {
        await prefs.setString(
          'commercial_registration_doc_path',
          _commercialRegistrationDoc!.path,
        );
      }
      if (_taxRegistrationDoc != null) {
        await prefs.setString(
          'tax_registration_doc_path',
          _taxRegistrationDoc!.path,
        );
      }
      if (_signatureAuthorizationDoc != null) {
        await prefs.setString(
          'signature_authorization_doc_path',
          _signatureAuthorizationDoc!.path,
        );
      }
      if (_leaseOrOwnershipDoc != null) {
        await prefs.setString(
          'lease_or_ownership_doc_path',
          _leaseOrOwnershipDoc!.path,
        );
      }

      _nextStage();
    }
  }

  void _previousStage() {
    if (_currentStage > 0) {
      setState(() {
        _currentStage--;
      });
    }
  }

  Future<void> _pickFile(void Function(File) onFilePicked) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf', 'png', 'jpeg'],
    );
    if (result != null) {
      setState(() {
        onFilePicked(File(result.files.single.path!));
      });
    }
  }

  void _onVendorTypeChanged(String? type) {
    if (type != null) {
      setState(() {
        _selectedVendorType = type;
      });
    }
  }

  int _getVendorTypeId(String vendorType) {
    switch (vendorType) {
      case 'seller':
        return 1;
      case 'realEstate':
        return 2;
      case 'factoryOwner':
        return 3;
      default:
        return 1;
    }
  }

  int _getRoleId(String vendorType) {
    switch (vendorType) {
      case 'seller':
        return 3;
      case 'realEstate':
        return 4;
      case 'factoryOwner':
        return 5;
      default:
        return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text('auth.signup'.tr()),
        backgroundColor: AppTheme.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.primary, AppTheme.secondary],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isTablet ? 32 : 16),
            child: Column(
              children: [
                SignupProgressBar(currentStage: _currentStage, stages: _stages),
                SizedBox(height: isTablet ? 40 : 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _buildStageContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageContent() {
    switch (_currentStage) {
      case 0:
        return _SignupProfileDetailsStage(
          key: const ValueKey('profile'),
          formKey: _formKey,
          fullNameEnController: _fullNameEnController,
          emailController: _emailController,
          phoneController: _phoneController,
          passwordController: _passwordController,
          confirmPasswordController: _confirmPasswordController,
          addressController: _addressController,
          ownerNameController: _ownerNameController,
          identityNumberController: _identityNumberController,
          taxNumberController: _taxNumberController,
          commercialRegistrationNumberController:
              _commercialRegistrationNumberController,
          selectedVendorType: _selectedVendorType,
          onVendorTypeChanged: _onVendorTypeChanged,
          onNext: _onProfileDetailsNext,
          profileImage: _profileImage,
          onImageSelect: () => _pickFile((file) => _profileImage = file),
          identityDoc: _identityDoc,
          onIdentityDocSelect: () => _pickFile((file) => _identityDoc = file),
          specialLicenseDoc: _specialLicenseDoc,
          onSpecialLicenseDocSelect: () =>
              _pickFile((file) => _specialLicenseDoc = file),
          commercialRegistrationDoc: _commercialRegistrationDoc,
          onCommercialRegistrationDocSelect: () =>
              _pickFile((file) => _commercialRegistrationDoc = file),
          taxRegistrationDoc: _taxRegistrationDoc,
          onTaxRegistrationDocSelect: () =>
              _pickFile((file) => _taxRegistrationDoc = file),
          signatureAuthorizationDoc: _signatureAuthorizationDoc,
          onSignatureAuthorizationDocSelect: () =>
              _pickFile((file) => _signatureAuthorizationDoc = file),
          leaseOrOwnershipDoc: _leaseOrOwnershipDoc,
          onLeaseOrOwnershipDocSelect: () =>
              _pickFile((file) => _leaseOrOwnershipDoc = file),
        );
      case 1:
        return SignupTermsPolicy(
          key: const ValueKey('terms'),
          onBack: _previousStage,
          onNext: _nextStage,
        );
      case 2:
        return SignupPackages(
          key: const ValueKey('packages'),
          onBack: _previousStage,
          onNext: _nextStage,
          selectedVendorType: _selectedVendorType,
        );
      case 3:
        return SignupVerification(
          key: const ValueKey('verification'),
          onBack: _previousStage,
          phoneController: _phoneController.text,
          passwordController: _passwordController.text,
          onSignup: () {
            /* Final submission logic might go here if needed */
          },
          isLoading: _isLoading,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// --- WIDGETS ---

class _SignupProfileDetailsStage extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameEnController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController addressController;
  final TextEditingController ownerNameController;
  final TextEditingController identityNumberController;
  final TextEditingController taxNumberController;
  final TextEditingController commercialRegistrationNumberController;
  final String selectedVendorType;
  final void Function(String?) onVendorTypeChanged;
  final VoidCallback onNext;
  final File? profileImage;
  final VoidCallback onImageSelect;
  final File? identityDoc;
  final VoidCallback onIdentityDocSelect;
  final File? specialLicenseDoc;
  final VoidCallback onSpecialLicenseDocSelect;
  final File? commercialRegistrationDoc;
  final VoidCallback onCommercialRegistrationDocSelect;
  final File? taxRegistrationDoc;
  final VoidCallback onTaxRegistrationDocSelect;
  final File? signatureAuthorizationDoc;
  final VoidCallback onSignatureAuthorizationDocSelect;
  final File? leaseOrOwnershipDoc;
  final VoidCallback onLeaseOrOwnershipDocSelect;

  const _SignupProfileDetailsStage({
    super.key,
    required this.formKey,
    required this.fullNameEnController,
    required this.emailController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.addressController,
    required this.ownerNameController,
    required this.identityNumberController,
    required this.taxNumberController,
    required this.commercialRegistrationNumberController,
    required this.selectedVendorType,
    required this.onVendorTypeChanged,
    required this.onNext,
    this.profileImage,
    required this.onImageSelect,
    this.identityDoc,
    required this.onIdentityDocSelect,
    this.specialLicenseDoc,
    required this.onSpecialLicenseDocSelect,
    this.commercialRegistrationDoc,
    required this.onCommercialRegistrationDocSelect,
    this.taxRegistrationDoc,
    required this.onTaxRegistrationDocSelect,
    this.signatureAuthorizationDoc,
    required this.onSignatureAuthorizationDocSelect,
    this.leaseOrOwnershipDoc,
    required this.onLeaseOrOwnershipDocSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'vendorSignup.stages.profileDetails'.tr(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),
              _buildTextFormField(
                controller: fullNameEnController,
                label: 'vendorSignup.fullNameEn'.tr(),
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: emailController,
                label: 'auth.email'.tr(),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: phoneController,
                label: 'auth.phone'.tr(),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: addressController,
                label: 'vendorSignup.address'.tr(),
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: passwordController,
                label: 'auth.password'.tr(),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: confirmPasswordController,
                label: 'vendorSignup.confirmPassword'.tr(),
                obscureText: true,
                validator: (value) {
                  if (value != passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'vendorSignup.vendorType'.tr()),
              _buildVendorTypeSelector(),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'vendorSignup.vendorDetails'.tr()),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: ownerNameController,
                label: 'vendorSignup.ownerName'.tr(),
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: identityNumberController,
                label: 'vendorSignup.identityNumber'.tr(),
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: taxNumberController,
                label: 'vendorSignup.taxNumber'.tr(),
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: commercialRegistrationNumberController,
                label: 'vendorSignup.commercialRegNumber'.tr(),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'vendorSignup.documentUploads'.tr()),
              const SizedBox(height: 16),
              _buildFileUploadRow(
                label: 'vendorSignup.identity_doc'.tr(),
                file: identityDoc,
                onPickFile: onIdentityDocSelect,
              ),
              _buildFileUploadRow(
                label: 'vendorSignup.signature_authorization_doc'.tr(),
                file: signatureAuthorizationDoc,
                onPickFile: onSignatureAuthorizationDocSelect,
              ),
              _buildFileUploadRow(
                label: 'vendorSignup.commercial_registration_doc'.tr(),
                file: commercialRegistrationDoc,
                onPickFile: onCommercialRegistrationDocSelect,
              ),
              _buildFileUploadRow(
                label: 'vendorSignup.tax_registration_doc'.tr(),
                file: taxRegistrationDoc,
                onPickFile: onTaxRegistrationDocSelect,
              ),
              _buildFileUploadRow(
                label: 'vendorSignup.lease_or_ownership_doc'.tr(),
                file: leaseOrOwnershipDoc,
                onPickFile: onLeaseOrOwnershipDocSelect,
              ),
              _buildFileUploadRow(
                label: 'vendorSignup.special_license_doc'.tr(),
                file: specialLicenseDoc,
                onPickFile: onSpecialLicenseDocSelect,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'common.next'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator:
          validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return '$label is required';
            }
            return null;
          },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: AppTheme.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildVendorTypeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        color: Colors.grey[50],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedVendorType,
          isExpanded: true,
          items: ['seller', 'realEstate', 'factoryOwner']
              .map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Text('vendorSignup.vendorTypes.$type'.tr()),
                ),
              )
              .toList(),
          onChanged: onVendorTypeChanged,
        ),
      ),
    );
  }

Widget _buildFileUploadRow({
  required String label,
  required File? file,
  required VoidCallback onPickFile,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Container(
      constraints: BoxConstraints(maxWidth: 296), // Set a max width
      child: Row(
        children: [
          Flexible(
            child: Text(
              label.length > 20 ? '${label.substring(0, 20)}...' : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(width: 16),
          Flexible( // Make the button flexible
            child: OutlinedButton.icon(
              onPressed: onPickFile,
              icon: Icon(
                file == null ? Icons.upload_file : Icons.check_circle,
                color: file == null ? AppTheme.primary : Colors.green,
              ),
              label: Text(
                file == null ? 'Upload' : p.basename(file.path),
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: file == null ? AppTheme.primary : Colors.green,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}}
