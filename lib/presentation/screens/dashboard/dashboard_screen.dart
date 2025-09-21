import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_mobile/core/theme/app_theme.dart';
import 'package:ecommerce_mobile/presentation/blocs/orders_bloc.dart';
import 'package:ecommerce_mobile/presentation/blocs/payments_bloc.dart';
import 'package:ecommerce_mobile/presentation/blocs/products_bloc.dart';
import 'package:ecommerce_mobile/presentation/blocs/subscriptions_bloc.dart';
import 'package:ecommerce_mobile/presentation/screens/auth/login_screen.dart';
import 'package:ecommerce_mobile/presentation/screens/orders/orders_screen.dart';
import 'package:ecommerce_mobile/presentation/screens/payments/payments_screen.dart';
import 'package:ecommerce_mobile/presentation/screens/products/enhanced_products_screen.dart';
import 'package:ecommerce_mobile/presentation/screens/subscriptions/subscriptions_screen.dart';
import 'package:ecommerce_mobile/presentation/services/dashboard_service.dart';
import 'package:ecommerce_mobile/presentation/services/orders_service.dart';
import 'package:ecommerce_mobile/presentation/services/payments_service.dart';
import 'package:ecommerce_mobile/presentation/services/products_service.dart';
import 'package:ecommerce_mobile/presentation/services/subscriptions_service.dart';
import 'package:ecommerce_mobile/presentation/widgets/custom_bottom_navigation_bar.dart';
import 'package:ecommerce_mobile/views/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;
    final isLandscape = mediaQuery.orientation == Orientation.landscape;

    return Scaffold(
      appBar: _currentIndex == 0 ? _buildAppBar() : null,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: [
              _buildDashboardPage(isTablet, isLandscape),
              BlocProvider(
                create: (context) => ProductsBloc(ProductsService()),
                child: const EnhancedProductsScreen(),
              ),
              BlocProvider(
                create: (context) => OrdersBloc(OrdersService()),
                child: const OrdersScreen(),
              ),
              BlocProvider(
                create: (context) => PaymentsBloc(PaymentsService()),
                child: const PaymentsScreen(),
              ),
              BlocProvider(
                create: (context) => SubscriptionsBloc(SubscriptionsService()),
                child: const SubscriptionsScreen(),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
      floatingActionButton: _currentIndex == 0
          ? _buildFloatingActionButton()
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDashboardPage(bool isTablet, bool isLandscape) {
    return FutureBuilder<Map<String, dynamic>>(
      future: DashboardService().getVendorAnalytics(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                const SizedBox(height: 16),
                Text(
                  'dashboard.error_title'.tr(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (snapshot.hasData) {
          final data = snapshot.data!;

          // Extract data from the service response
          final vendor = data['vendor'] as Map<String, dynamic>? ?? {};
          final monthlyPerformance =
              data['monthlyPerformance'] as List<dynamic>? ?? [];
          final topProducts = data['topProducts'] as List<dynamic>? ?? [];

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeSection(vendor, isTablet),
                      SizedBox(height: isTablet ? 32.0 : 24.0),
                      _buildStatisticsGrid(vendor, isTablet, isLandscape),
                      SizedBox(height: isTablet ? 32.0 : 24.0),
                      _buildMonthlyPerformanceSection(
                        monthlyPerformance,
                        isTablet,
                      ),
                      SizedBox(height: isTablet ? 32.0 : 24.0),
                      _buildTopProductsSection(topProducts, isTablet),
                      const SizedBox(height: 100), // Bottom padding for FAB
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Center(child: Text('dashboard.no_data_available'.tr()));
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'dashboard.title'.tr(),
        style: AppTheme.titleLarge.copyWith(
          color: AppTheme.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: AppTheme.primary,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.language, color: AppTheme.white),
          onPressed: _showLanguageDialog,
          tooltip: 'Change Language',
        ),
        IconButton(
          icon: const Icon(Icons.store_rounded, color: AppTheme.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          },
          tooltip: 'dashboard.title'.tr(),
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: AppTheme.white),
          onPressed: _showLogoutDialog,
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(Map<String, dynamic> vendor, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 24.0 : 20.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'dashboard.welcome'.tr(),
            style: AppTheme.titleLarge.copyWith(
              color: AppTheme.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            vendor['vendor_name'] ?? 'Vendor',
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${vendor['vendor_email'] ?? ''} | ${vendor['vendor_phone'] ?? ''}',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(
                'dashboard.total_products'.tr(),
                _parseIntValue(vendor['total_products']).toString(),
                Icons.inventory,
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                'dashboard.total_orders'.tr(),
                _parseIntValue(vendor['total_orders']).toString(),
                Icons.shopping_cart,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.white, size: 16),
          const SizedBox(width: 6),
          Text(
            '$label: $value',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsGrid(
    Map<String, dynamic> vendor,
    bool isTablet,
    bool isLandscape,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'dashboard.statistics'.tr(),
          style: AppTheme.headlineSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isTablet ? (isLandscape ? 4 : 3) : 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isTablet ? 1.8 : 1.6,
          children: [
            _buildStatCard(
              icon: Icons.shopping_cart,
              title: 'dashboard.total_orders'.tr(),
              value: _parseIntValue(vendor['total_orders']).toString(),
              color: AppTheme.primary,
              isTablet: isTablet,
            ),
            _buildStatCard(
              icon: Icons.attach_money,
              title: 'dashboard.total_revenue'.tr(),
              value: _formatCurrency(vendor['total_revenue']),
              color: AppTheme.success,
              isTablet: isTablet,
            ),
            _buildStatCard(
              icon: Icons.inventory,
              title: 'dashboard.total_products'.tr(),
              value: _parseIntValue(vendor['total_products']).toString(),
              color: AppTheme.info,
              isTablet: isTablet,
            ),
            _buildStatCard(
              icon: Icons.trending_up,
              title: 'dashboard.total_commission'.tr(),
              value: _formatCurrency(vendor['total_commission']),
              color: AppTheme.warning,
              isTablet: isTablet,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required bool isTablet,
  }) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 20.0 : 10.0),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: isTablet ? 24 : 17),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              value,
              style: AppTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              title,
              style: AppTheme.bodySmall.copyWith(color: AppTheme.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyPerformanceSection(
    List<dynamic> monthlyPerformance,
    bool isTablet,
  ) {
    if (monthlyPerformance.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'dashboard.monthly_performance'.tr(),
          style: AppTheme.headlineSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: AppTheme.grey.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              _buildPerformanceHeader(),
              ...monthlyPerformance.map(
                (performance) => _buildPerformanceRow(performance, isTablet),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'dashboard.month'.tr(),
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,

                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              'dashboard.orders'.tr(),

              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,

                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              'dashboard.commission'.tr(),
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceRow(Map<String, dynamic> performance, bool isTablet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.grey.withOpacity(0.2)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 12.0 : 8.0,
          horizontal: 16,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                performance['month'] ?? '',
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(
                _parseIntValue(performance['orders']).toString(),
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(
                _formatCurrency(performance['commission']),
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.success,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProductsSection(List<dynamic> topProducts, bool isTablet) {
    if (topProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'dashboard.top_products'.tr(),
              style: AppTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => _onTabTapped(1), // Navigate to products
              child: Text(
                'dashboard.view_all'.tr(),
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: AppTheme.grey.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              _buildProductHeader(),
              ...topProducts
                  .take(5)
                  .map((product) => _buildProductRow(product, isTablet)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'dashboard.product_name'.tr(),
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,

                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              'dashboard.orders'.tr(),
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,

                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              'dashboard.revenue'.tr(),
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,

                color: AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductRow(Map<String, dynamic> product, bool isTablet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.grey.withOpacity(0.2)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isTablet ? 12.0 : 8.0,
          horizontal: 16,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                product['product_name'] ?? '',
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(
                _parseIntValue(product['times_ordered']).toString(),
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(
                _formatCurrency(product['total_revenue']),
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.success,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      heroTag: 'dashboard_refresh_fab',
      onPressed: () {
        setState(() {});
      },
      backgroundColor: AppTheme.primary,
      child: const Icon(Icons.refresh, color: AppTheme.white),
    );
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0 ${'products.currency_symbol'.tr()}';

    double numericAmount;
    if (amount is String) {
      numericAmount = double.tryParse(amount) ?? 0.0;
    } else if (amount is int) {
      numericAmount = amount.toDouble();
    } else if (amount is double) {
      numericAmount = amount;
    } else {
      numericAmount = 0.0;
    }

    return '${numericAmount.toStringAsFixed(0)} ${'products.currency_symbol'.tr()}';
  }

  int _parseIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  double _parseDoubleValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return '';

    String dateString = dateValue.toString();
    final date = DateTime.tryParse(dateString);
    if (date == null) {
      return dateString;
    }
    return '${date.month}/${date.day}/${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return AppTheme.success;
      case 'pending':
        return AppTheme.warning;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.info;
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('dashboard.logout'.tr()),
        content: Text('dashboard.logout_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('common.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('vendor_user_data');
              await prefs.remove('token');

              // Navigate to login screen
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
            child: Text('dashboard.logout'.tr()),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    // Get current locale
    final currentLocale = context.locale;
    final isEnglish = currentLocale.languageCode == 'en';

    // Switch to the other language
    final newLocale = isEnglish ? const Locale('ar') : const Locale('en');

    // Update the locale
    context.setLocale(newLocale);

    // Show a brief snackbar to indicate the language change
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEnglish ? 'Switched to Arabic' : 'تم التبديل إلى الإنجليزية',
          style: const TextStyle(fontSize: 14),
        ),
        backgroundColor: AppTheme.success,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _openSubscriptionsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const SubscriptionsScreen()),
    );
  }
}
