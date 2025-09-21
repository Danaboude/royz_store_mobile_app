import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';

import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;

class SignupPackages extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String selectedVendorType;

  const SignupPackages({
    super.key,
    required this.onBack,
    required this.onNext,
    required this.selectedVendorType,
  });

  @override
  State<SignupPackages> createState() => _SignupPackagesState();
}

class _SignupPackagesState extends State<SignupPackages> {
  int? _selectedPackageId;
  int _selectedDuration = 30;
  int _numProducts = 1;
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<Map<String, dynamic>> _packages = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      int vendorTypeId;
      switch (widget.selectedVendorType) {
        case 'seller':
          vendorTypeId = 1;
          break;
        case 'realEstate':
          vendorTypeId = 2;
          break;
        case 'factoryOwner':
          vendorTypeId = 3;
          break;
        default:
          vendorTypeId = 1;
      }

      final apiService = ApiService();
      final response = await apiService.get(
        '/subscriptions/packages/vendor-type/$vendorTypeId',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        setState(() {
          _packages = data.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load packages: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading packages: $e';
        _isLoading = false;
      });
    }
  }


Future<void> _submitSignup() async {
  setState(() {
    _isSubmitting = true;
  });

  try {
    final prefs = await SharedPreferences.getInstance();

    final data = {
      'name': prefs.getString('name'),
      'email': prefs.getString('email'),
      'password': prefs.getString('password'),
      'phone': prefs.getString('phone'),
      'address': prefs.getString('address'),
      'vendor_type_id': prefs.getInt('vendor_type_id'),
      'roleId': prefs.getInt('roleId'),
      'package_id': _selectedPackageId,
      'duration_months': _selectedDuration == 30 ? 1 : 0,
      'duration_days': _selectedDuration == 14 ? 14 : 0,
      'num_products': _numProducts,
      'auto_renew': true,
      'owner_name': prefs.getString('owner_name'),
      'identity_number': prefs.getString('identity_number'),
      'tax_number': prefs.getString('tax_number'),
      'commercial_registration_number':
          prefs.getString('commercial_registration_number'),
    };

    final filePaths = {
      'identity_doc': prefs.getString('identity_doc_path'),
      'special_license_doc': prefs.getString('special_license_doc_path'),
      'commercial_registration_doc':
          prefs.getString('commercial_registration_doc_path'),
      'tax_registration_doc': prefs.getString('tax_registration_doc_path'),
      'signature_authorization_doc':
          prefs.getString('signature_authorization_doc_path'),
      'lease_or_ownership_doc':
          prefs.getString('lease_or_ownership_doc_path'),
    };

    // Attach files with explicit content type
    for (var entry in filePaths.entries) {
      if (entry.value != null) {
        final ext = p.extension(entry.value!).toLowerCase();
        MediaType? mediaType;

        if (ext == '.jpg' || ext == '.jpeg') {
          mediaType = MediaType('image', 'jpeg');
        } else if (ext == '.png') {
          mediaType = MediaType('image', 'png');
        } else if (ext == '.pdf') {
          mediaType = MediaType('application', 'pdf');
        }

        if (mediaType != null) {
          data[entry.key] = await MultipartFile.fromFile(
            entry.value!,
            filename: p.basename(entry.value!),
            contentType: mediaType,
          );
        } else {
          debugPrint("Skipping unsupported file: ${entry.value}");
        }
      }
    }

    final formData = FormData.fromMap(data.cast<String, dynamic>());

    final dio = Dio(
      BaseOptions(
        baseUrl: "https://api.royzstore.com",
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          // ⚡ Don't hardcode Content-Type here, Dio sets multipart automatically
        },
      ),
    );

    final response = await dio.post(
      '/auth/signupVendor',
      data: formData,
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      widget.onNext();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Signup failed: ${response.data?['error'] ?? 'Unknown error'}',
            ),
          ),
        );
      }
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildHeader(isTablet),
          SizedBox(height: isTablet ? 32 : 24),
          if (_isLoading)
            _buildLoadingState(isTablet)
          else if (_error != null)
            _buildErrorState(isTablet)
          else ...[
            _buildPackagesGrid(isTablet),
            SizedBox(height: isTablet ? 32 : 24),
            if (widget.selectedVendorType == 'realEstate') ...[
              _buildDurationSelection(isTablet),
              SizedBox(height: isTablet ? 24 : 16),
            ],
            _buildProductCountSelection(isTablet),
            SizedBox(height: isTablet ? 32 : 24),
          ],
          _buildNavigationButtons(isTablet),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isTablet) {
    return Column(
      children: [
        Text(
          tr('Choose.Your.Package'),
          style: TextStyle(
            fontSize: isTablet ? 32 : 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 12),
        Text(
          tr('Select.the.perfect.package.for.your.business'),
          style: TextStyle(
            fontSize: isTablet ? 18 : 16,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoadingState(bool isTablet) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.primary),
            SizedBox(height: 16),
            Text(
              tr('Loading.packages...'),
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(bool isTablet) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppTheme.error),
            SizedBox(height: 16),
            Text(
              tr('Failed.to.load.packages'),
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                color: AppTheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              _error ?? 'Unknown error',
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPackages,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(tr('Retry')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackagesGrid(bool isTablet) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 600;

        return GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isSmallScreen ? 1 : 3,
            childAspectRatio: isSmallScreen ? 1.2 : 0.8,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: _packages.length,
          itemBuilder: (context, index) {
            final package = _packages[index];
            final isSelected = _selectedPackageId == package['package_id'];
            final isPopular = package['is_popular'] == 1;

            return _buildPackageCard(package, isSelected, isPopular, isTablet);
          },
        );
      },
    );
  }

  Widget _buildPackageCard(
    Map<String, dynamic> package,
    bool isSelected,
    bool isPopular,
    bool isTablet,
  ) {
    final name = package['name_ar'] ?? package['name_en'] ?? 'Package';
    final description =
        package['description_ar'] ?? package['description_en'] ?? '';
    final features = package['features_ar'] is List
        ? (package['features_en'] as List).cast<String>()
        : package['features_ar'] is List
        ? (package['features_ar'] as List).cast<String>()
        : [];
    final maxProducts = package['max_products'] ?? 0;
    final commissionRate = package['commission_rate'] ?? 0.0;
    final durationMonths = package['duration_months'] ?? 1;
    final price2Weeks = package['price_2weeks'];
    final vendorTypeName =
        package['vendor_type_name_ar'] ?? package['vendor_type_name_en'] ?? '';

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPackageId = package['package_id'];
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary
              : AppTheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppTheme.primary
                : AppTheme.primary.withOpacity(0.3),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppTheme.primary.withOpacity(0.3)
                  : Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (isPopular)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tr('most.popular'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(isTablet ? 24 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? Colors.white : Colors.grey[300],
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                size: 14,
                                color: AppTheme.primary,
                              )
                            : null,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: isTablet ? 20 : 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${package['price']}',
                                  style: TextStyle(
                                    fontSize: isTablet ? 28 : 24,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.primary,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  '/${durationMonths > 1 ? '$durationMonths months' : 'month'}',
                                  style: TextStyle(
                                    fontSize: isTablet ? 12 : 10,
                                    color: isSelected
                                        ? Colors.white70
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            if (price2Weeks != null && price2Weeks > 0) ...[
                              SizedBox(height: 4),
                              Text(
                                '\${price2Weeks.toStringAsFixed(2)} / 2 weeks',
                                style: TextStyle(
                                  fontSize: isTablet ? 12 : 10,
                                  color: isSelected
                                      ? Colors.white60
                                      : AppTheme.textSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${maxProducts.toString()} products',
                          style: TextStyle(
                            fontSize: isTablet ? 12 : 10,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.1)
                          : AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white.withOpacity(0.3)
                            : AppTheme.primary.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Commission: ${(commissionRate is String ? double.tryParse(commissionRate) ?? 0.0 : commissionRate).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: isTablet ? 12 : 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppTheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: isTablet ? 13 : 11,
                      color: isSelected
                          ? Colors.white70
                          : AppTheme.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              tr('Features:'),
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.primary,
                              ),
                            ),
                            Spacer(),
                            if (vendorTypeName.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withOpacity(0.2)
                                      : AppTheme.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  vendorTypeName,
                                  style: TextStyle(
                                    fontSize: isTablet ? 10 : 8,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 6),
                        Expanded(
                          child: ListView.builder(
                            itemCount: features.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.only(bottom: 3),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: isTablet ? 14 : 12,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.green,
                                    ),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        features[index],
                                        style: TextStyle(
                                          fontSize: isTablet ? 11 : 9,
                                          color: isSelected
                                              ? Colors.white70
                                              : AppTheme.textSecondary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationSelection(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Subscription.Duration:'),
          style: TextStyle(
            fontSize: isTablet ? 18 : 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildDurationOption(14, tr('2Weeks'), isTablet)),
            SizedBox(width: 12),
            Expanded(child: _buildDurationOption(30, tr('1Month'), isTablet)),
          ],
        ),
      ],
    );
  }

  Widget _buildDurationOption(int duration, String label, bool isTablet) {
    final isSelected = _selectedDuration == duration;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDuration = duration;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: isTablet ? 16 : 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isTablet ? 16 : 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildProductCountSelection(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Number.of.Products:'),
          style: TextStyle(
            fontSize: isTablet ? 18 : 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  if (_numProducts > 1) {
                    setState(() {
                      _numProducts--;
                    });
                  }
                },
                icon: Icon(Icons.remove, color: AppTheme.primary),
              ),
              Expanded(
                child: Text(
                  '$_numProducts',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _numProducts++;
                  });
                },
                icon: Icon(Icons.add, color: AppTheme.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(bool isTablet) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: isTablet ? 56 : 50,
            child: OutlinedButton(
              onPressed: widget.onBack,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppTheme.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.arrow_back,
                    size: isTablet ? 20 : 18,
                    color: AppTheme.primary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    tr('Back'),
                    style: TextStyle(
                      fontSize: isTablet ? 18 : 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: isTablet ? 56 : 50,
            child: ElevatedButton(
              onPressed: (_selectedPackageId != null && !_isSubmitting)
                  ? _submitSignup
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 8,
                shadowColor: Colors.black.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          tr('Next'),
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
          ),
        ),
      ],
    );
  }
}
