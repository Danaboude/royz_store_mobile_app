import 'package:ecommerce_mobile/services/dio_client.dart';
import 'package:ecommerce_mobile/services/notification_service.dart';
import 'package:ecommerce_mobile/views/home_page.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_theme.dart';

class SignupVerification extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onSignup;
  final bool isLoading;
  String phoneController;
  String passwordController;

  SignupVerification({
    super.key,
    required this.onBack,
    required this.onSignup,
    required this.isLoading,
    required this.passwordController,
    required this.phoneController,
  });

  @override
  State<SignupVerification> createState() => _SignupVerificationState();
}

class _SignupVerificationState extends State<SignupVerification> {
  bool _isLoading = false;

  Future<void> verifyOtp() async {
    setState(() {
      _isLoading = true;
    });
    // Navigate to dashboard
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Container(
      color: AppTheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified, size: isTablet ? 80 : 64, color: AppTheme.white),
          SizedBox(height: 24),
          Text(
            'vendorSignup.verificationTitle'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 24 : 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 30),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: isTablet ? 56 : 50,
                  child: ElevatedButton(
                    onPressed: widget.onBack,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.white.withOpacity(0.2),
                      foregroundColor: AppTheme.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppTheme.white.withOpacity(0.3),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_back, size: isTablet ? 20 : 18),
                        SizedBox(width: 8),
                        Text(
                          'common.back'.tr(),
                          style: TextStyle(
                            fontSize: isTablet ? 16 : 14,
                            fontWeight: FontWeight.bold,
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
                    onPressed: _isLoading ? null : verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.white,
                      foregroundColor: AppTheme.primary,
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: widget.isLoading
                        ? CircularProgressIndicator(
                            color: AppTheme.primary,
                            strokeWidth: 2,
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check, size: isTablet ? 20 : 18),
                              SizedBox(width: 8),
                              Text(
                                tr('vendorSignup.stages.done'),
                                style: TextStyle(
                                  fontSize: isTablet ? 16 : 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
