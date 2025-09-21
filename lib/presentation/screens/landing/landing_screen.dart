import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart' show EasyLocalization;

import '../../../core/blocs/language/language_bloc.dart';
import '../../../core/blocs/auth/auth_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../auth/login_screen.dart';
import '../auth/signup_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _buttonController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _buttonAnimation;
  late Animation<double> _pulseAnimation;

  String _activeTab = 'factories';
  bool _isContentVisible = true;
  bool _isFirstTime = true;

  @override
  void initState() {
    super.initState();
    _checkFirstTime();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _buttonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.elasticOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
    _slideController.forward();
    Future.delayed(const Duration(milliseconds: 600), () {
      _buttonController.forward();
    });
    _pulseController.repeat(reverse: true);
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstTime = prefs.getBool('is_first_time') ?? true;
    final token = prefs.getString('token');

    setState(() {
      _isFirstTime = isFirstTime;
    });

    // If not first time and has token, check if user is vendor and navigate accordingly
    if (!isFirstTime && token != null) {
      // Check if user is vendor (role 3, 4, or 5)
      _checkVendorStatus(token);
    }
  }

  Future<void> _checkVendorStatus(String token) async {
    try {
      // This would be your API call to check user role
      // For now, we'll simulate the check
      // In real implementation, you'd call your backend API
      // final response = await http.get('/api/auth/me', headers: {'Authorization': 'Bearer $token'});
      // final userRole = response.data['user']['role_id'];
      // if (userRole == 3 || userRole == 4 || userRole == 5) {
      //   Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => VendorDashboard()));
      // }
    } catch (e) {
      // Handle error
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _buttonController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _changeTab(String tab) {
    setState(() {
      _activeTab = tab;
      _isContentVisible = false;
    });

    Future.delayed(const Duration(milliseconds: 150), () {
      setState(() {
        _isContentVisible = true;
      });
    });
  }

  void _navigateToLogin() async {
    // Mark first time as completed
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_first_time', false);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToSignup() async {
    // Mark first time as completed
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_first_time', false);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SignupScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = context.locale.languageCode == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final isMobile = screenWidth < 600;
    final isDesktop = screenWidth > 1200;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Enhanced Language Switcher
            _buildEnhancedLanguageSwitcher(context, isRTL),

            // Enhanced Hero Section
            _buildEnhancedHeroSection(
              context,
              isRTL,
              isTablet,
              isMobile,
              isDesktop,
            ),

            // Enhanced Services Tabs Section
            _buildEnhancedServicesTabsSection(context, isRTL, isTablet),

            // Enhanced Become Vendor Section
            _buildEnhancedBecomeVendorSection(context, isRTL, isTablet),

            // Enhanced Features Section
            _buildEnhancedFeaturesSection(context, isRTL, isTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedLanguageSwitcher(BuildContext context, bool isRTL) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: AppTheme.primary.withOpacity(0.95),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.95),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildEnhancedLanguageButton(context, 'en', 'English', isRTL),
                _buildEnhancedLanguageButton(context, 'ar', 'العربية', isRTL),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedLanguageButton(
    BuildContext context,
    String code,
    String label,
    bool isRTL,
  ) {
    final currentLocale =
        EasyLocalization.of(context)?.locale ?? const Locale('en');
    final isSelected = currentLocale.languageCode == code;

    return GestureDetector(
      onTap: () async {
        try {
          // Change the app's locale using EasyLocalization
          final newLocale = Locale(code);
          await context.setLocale(newLocale);

          // Language change is handled by EasyLocalization
          // No need to manually update LanguageBloc here

          // Show feedback to user
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  code == 'ar'
                      ? 'تم تغيير اللغة إلى العربية'
                      : 'Language changed to English',
                ),
                duration: const Duration(seconds: 2),
                backgroundColor: AppTheme.primary,
              ),
            );
          }
        } catch (e) {
          // Handle error
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error changing language: $e'),
                backgroundColor: AppTheme.error,
              ),
            );
          }
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.primary : AppTheme.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedHeroSection(
    BuildContext context,
    bool isRTL,
    bool isTablet,
    bool isMobile,
    bool isDesktop,
  ) {
    return Container(
      width: double.infinity,
      height: isTablet
          ? 700
          : isMobile
          ? 600
          : 650,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primary.withOpacity(0.95),
            AppTheme.primary.withOpacity(0.98),
          ],
        ),
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet
                  ? 80
                  : isMobile
                  ? 24
                  : 50,
              vertical: 50,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Enhanced App Logo with Pulse Animation
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: isTablet
                            ? 160
                            : isMobile
                            ? 100
                            : 120,
                        height: isTablet
                            ? 160
                            : isMobile
                            ? 100
                            : 120,
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 25,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.store,
                          size: isTablet
                              ? 80
                              : isMobile
                              ? 50
                              : 60,
                          color: AppTheme.primary,
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(
                  height: isTablet
                      ? 60
                      : isMobile
                      ? 40
                      : 50,
                ),

                // Enhanced Headline
                Text(
                  'landing.infoPages.vendorHero.headline'.tr(),
                  style: TextStyle(
                    fontSize: isTablet
                        ? 64
                        : isMobile
                        ? 32
                        : 48,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.white,
                    height: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: isTablet
                      ? 30
                      : isMobile
                      ? 20
                      : 25,
                ),

                // Enhanced Subheadline
                Text(
                  'landing.infoPages.vendorHero.subheadline'.tr(),
                  style: TextStyle(
                    fontSize: isTablet
                        ? 32
                        : isMobile
                        ? 18
                        : 26,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.white.withOpacity(0.9),
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: isTablet
                      ? 60
                      : isMobile
                      ? 14
                      : 50,
                ),

                // Enhanced Login/Signup Buttons
                FadeTransition(
                  opacity: _buttonAnimation,
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0, 0.5),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _buttonController,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: _buildEnhancedAuthButtons(
                      context,
                      isRTL,
                      isTablet,
                      isMobile,
                    ),
                  ),
                ),
                SizedBox(
                  height: isTablet
                      ? 60
                      : isMobile
                      ? 14
                      : 50,
                ),

                // Enhanced Features
                if (!isMobile) _buildEnhancedFeatures(context, isTablet),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedAuthButtons(
    BuildContext context,
    bool isRTL,
    bool isTablet,
    bool isMobile,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          // Enhanced Login Button
          Container(
            width: double.infinity,
            height: isTablet
                ? 70
                : isMobile
                ? 56
                : 62,
            margin: EdgeInsets.only(
              bottom: isTablet
                  ? 24
                  : isMobile
                  ? 18
                  : 20,
            ),
            child: ElevatedButton(
              onPressed: _navigateToLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.white,
                foregroundColor: AppTheme.primary,
                elevation: 12,
                shadowColor: Colors.black.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet
                      ? 50
                      : isMobile
                      ? 28
                      : 36,
                  vertical: isTablet
                      ? 18
                      : isMobile
                      ? 14
                      : 16,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.login,
                    size: isTablet
                        ? 28
                        : isMobile
                        ? 22
                        : 24,
                  ),
                  SizedBox(
                    width: isTablet
                        ? 16
                        : isMobile
                        ? 10
                        : 12,
                  ),
                  Text(
                    'auth.login'.tr(),
                    style: TextStyle(
                      fontSize: isTablet
                          ? 22
                          : isMobile
                          ? 18
                          : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Enhanced Signup Button
          SizedBox(
            width: double.infinity,
            height: isTablet
                ? 70
                : isMobile
                ? 56
                : 62,
            child: ElevatedButton(
              onPressed: _navigateToSignup,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondary,
                foregroundColor: AppTheme.primary,
                elevation: 12,
                shadowColor: Colors.black.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet
                      ? 50
                      : isMobile
                      ? 28
                      : 36,
                  vertical: isTablet
                      ? 18
                      : isMobile
                      ? 14
                      : 16,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add,
                    size: isTablet
                        ? 28
                        : isMobile
                        ? 22
                        : 24,
                  ),
                  SizedBox(
                    width: isTablet
                        ? 16
                        : isMobile
                        ? 10
                        : 12,
                  ),
                  Text(
                    'auth.signup'.tr(),
                    style: TextStyle(
                      fontSize: isTablet
                          ? 22
                          : isMobile
                          ? 18
                          : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedButton(
    BuildContext context,
    String text,
    Color bgColor,
    Color textColor,
    VoidCallback onTap,
    bool isTablet,
  ) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 40 : 28,
          vertical: isTablet ? 18 : 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 10,
        shadowColor: Colors.black.withOpacity(0.3),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isTablet ? 20 : 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEnhancedFeatures(BuildContext context, bool isTablet) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildEnhancedFeature(
          context,
          'landing.infoPages.vendorHero.feature1'.tr(),
          isTablet,
        ),
        _buildEnhancedFeature(
          context,
          'landing.infoPages.vendorHero.feature2'.tr(),
          isTablet,
        ),
        _buildEnhancedFeature(
          context,
          'landing.infoPages.vendorHero.feature3'.tr(),
          isTablet,
        ),
      ],
    );
  }

  Widget _buildEnhancedFeature(
    BuildContext context,
    String text,
    bool isTablet,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.white.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppTheme.white,
          fontSize: isTablet ? 18 : 16,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildEnhancedServicesTabsSection(
    BuildContext context,
    bool isRTL,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      color: AppTheme.primary,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 60 : 24,
        vertical: 60,
      ),
      child: Column(
        children: [
          // Enhanced Title
          Text(
            'landing.infoPages.servicesTabs.title'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 48 : 36,
              fontWeight: FontWeight.bold,
              color: AppTheme.white,
            ),
            textAlign: isRTL ? TextAlign.right : TextAlign.left,
          ),
          SizedBox(height: 40),

          // Enhanced Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['factories', 'malls', 'shops', 'services'].map((tab) {
                return _buildEnhancedTab(context, tab, isRTL);
              }).toList(),
            ),
          ),
          SizedBox(height: 40),

          // Enhanced Content
          AnimatedOpacity(
            opacity: _isContentVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 400),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: AppTheme.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.white.withOpacity(0.3)),
              ),
              child: Text(
                'landing.infoPages.servicesTabs.${_activeTab}Content'.tr(),
                style: TextStyle(
                  color: AppTheme.white,
                  fontSize: isTablet ? 20 : 18,
                  height: 1.6,
                ),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTab(BuildContext context, String tab, bool isRTL) {
    final isActive = _activeTab == tab;

    return GestureDetector(
      onTap: () => _changeTab(tab),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 24),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? AppTheme.secondary : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Text(
          'landing.infoPages.servicesTabs.$tab'.tr(),
          style: TextStyle(
            color: isActive ? AppTheme.secondary : AppTheme.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedBecomeVendorSection(
    BuildContext context,
    bool isRTL,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      color: AppTheme.primary,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 60 : 24,
        vertical: 80,
      ),
      child: Column(
        children: [
          Text(
            'landing.infoPages.becomeVendorSection.title'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 56 : 40,
              fontWeight: FontWeight.bold,
              color: AppTheme.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 30),
          Text(
            'landing.infoPages.becomeVendorSection.description'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 24 : 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.white.withOpacity(0.9),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 50),
          _buildEnhancedButton(
            context,
            'landing.infoPages.becomeVendorSection.button'.tr(),
            AppTheme.secondary,
            AppTheme.primary,
            _navigateToSignup,
            isTablet,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedFeaturesSection(
    BuildContext context,
    bool isRTL,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      color: AppTheme.background,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 60 : 24,
        vertical: 80,
      ),
      child: Column(
        children: [
          Text(
            'landing.whyChooseRoyz'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 48 : 36,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 50),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            children: [
              _buildEnhancedFeatureCard(context, 'marketing', isTablet),
              _buildEnhancedFeatureCard(context, 'ecommerce', isTablet),
              _buildEnhancedFeatureCard(context, 'growth', isTablet),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedFeatureCard(
    BuildContext context,
    String feature,
    bool isTablet,
  ) {
    return Container(
      width: isTablet ? 300 : 250,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _getFeatureIcon(feature),
              size: isTablet ? 56 : 48,
              color: AppTheme.primary,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'landing.infoPages.vendorDeitels.features.$feature.title'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 24 : 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'landing.infoPages.vendorDeitels.features.$feature.desc'.tr(),
            style: TextStyle(
              fontSize: isTablet ? 18 : 16,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFeatureIcon(String feature) {
    switch (feature) {
      case 'marketing':
        return Icons.campaign;
      case 'ecommerce':
        return Icons.store;
      case 'growth':
        return Icons.trending_up;
      default:
        return Icons.star;
    }
  }
}
