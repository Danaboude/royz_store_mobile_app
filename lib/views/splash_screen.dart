import 'package:ecommerce_mobile/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import 'home_page.dart';
import 'user_type_selection_screen.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _textController;
  String _displayedText = '';
  String _appName = '';
  int _textIndex = 0;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _appName = tr('app.name');
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..addListener(_typeWriterEffect);
    _textController.forward();
    _startSplashWithTransition();
  }

  void _typeWriterEffect() {
    final int total = _appName.length;
    final int current = (_textController.value * total).floor();
    if (current != _textIndex && current <= total) {
      setState(() {
        _displayedText = _appName.substring(0, current);
        _textIndex = current;
      });
    }
  }

  void _startSplashWithTransition() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!_navigated && mounted) {
      _navigated = true;
      
      try {
        final prefs = await SharedPreferences.getInstance();
        final hasSelectedUserType = prefs.getBool('has_selected_user_type') ?? false;
        final vendorUserData = prefs.getString('vendor_user_data');
                Widget nextScreen;
        
        if (hasSelectedUserType) {
          // Check if user has vendor data
          if (vendorUserData != null && vendorUserData.isNotEmpty) {
            // User has vendor data, go to dashboard
            nextScreen = const DashboardScreen();
          } else {
            // User has selected type but no vendor data, go to home page
            nextScreen = const HomePage();
          }
        } else {
          // First time user, show user type selection
          nextScreen = const UserTypeSelectionScreen();
        }
        
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      } catch (e) {
        // Fallback to user type selection screen
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const UserTypeSelectionScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final media = MediaQuery.of(context);
    final double nameFont = (media.size.width * 0.09).clamp(22, 38);
    final double topSpace = (media.size.height * 0.22).clamp(40, 140);
    final double bottomSpace = (media.size.height * 0.12).clamp(24, 80);
    final double creditFont = (media.size.width * 0.032).clamp(10, 15);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: topSpace, bottom: bottomSpace),
                child: AnimatedBuilder(
                  animation: _textController,
                  builder: (context, child) => Text(
                    _displayedText,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: nameFont,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: media.size.height * 0.03,
              child: Text(
                kAppCredit,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary.withOpacity(0.6),
                  fontSize: creditFont,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.02,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
