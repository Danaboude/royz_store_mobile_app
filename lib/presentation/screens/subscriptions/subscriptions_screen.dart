import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/theme/app_theme.dart';
import '../../services/subscriptions_service.dart';
import '../../../core/services/auth_service.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _subscriptions = [];
  List<Map<String, dynamic>> _availablePackages = [];
  final SubscriptionsService _subscriptionsService = SubscriptionsService();
  final AuthService _authService = AuthService();

  // Upgrade dialog states
  bool _showUpgradeDialog = false;
  Map<String, dynamic>? _selectedSubscription;
  final TextEditingController _numProductsController = TextEditingController();
  Map<String, dynamic>? _upgradePreview;

  // Upgrade plan dialog states
  bool _showUpgradePlanDialog = false;
  int? _selectedPackageId;
  String? _selectedDuration;
  String? _upgradePlanError;
  bool _upgradePlanLoading = false;

  void _handleShowUpgradePlanDialog() async {
    setState(() {
      _showUpgradePlanDialog = true;
    });
    
    // Force refresh packages when dialog opens
    await _loadAvailablePackages();
  }

  @override
  void initState() {
    super.initState();
    _loadSubscriptionData();
  }

  @override
  void dispose() {
    _numProductsController.dispose();
    super.dispose();
  }

  Future<void> _loadSubscriptionData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final subscriptions = await _subscriptionsService
          .getVendorSubscriptions();

      if (mounted) {
        setState(() {
          _subscriptions = subscriptions;
          _isLoading = false;
        });
      }
    } catch (e) {
            if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'subscriptions.load_error'.tr().replaceAll(
                '{error}',
                e.toString(),
              ),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _loadAvailablePackages() async {
    try {
      // Get the user's vendor type ID dynamically
      final roleId = await _getVendorRoleId();
      final vendorTypeId = _getVendorTypeId(roleId);
      
            final packages = await _subscriptionsService
          .getSubscriptionPackagesByVendorType(vendorTypeId);
      
                  for (var package in packages) {
              }
      
      // Filter packages to ensure they match the correct vendor type
      final filteredPackages = packages.where((package) => 
        package['vendor_type_id'] == vendorTypeId
      ).toList();
      
            setState(() {
        _availablePackages = filteredPackages;
      });
    } catch (e) {
            setState(() {
        _availablePackages = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: Text('subscriptions.title'.tr()),
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadSubscriptionData,
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _subscriptions.isEmpty
              ? _buildEmptyState()
              : _buildSubscriptionsList(isTablet),
          // Add dialogs
          floatingActionButton: _showUpgradePlanDialog
              ? null
              : FloatingActionButton(
                  onPressed: _handleShowUpgradePlanDialog,
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.white,
                  child: const Icon(Icons.add),
                ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        ),
        // Show upgrade plan dialog
        if (_showUpgradePlanDialog) _buildUpgradePlanDialog(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.subscriptions_outlined,
            size: 64,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'subscriptions.no_subscriptions_found'.tr(),
            style: AppTheme.titleLarge.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'subscriptions.subscribe_to_get_started'.tr(),
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _handleShowUpgradePlanDialog,
            child: Text('subscriptions.subscribe_now'.tr()),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionsList(bool isTablet) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = MediaQuery.of(context).size.height;
        final isSmallScreen = screenHeight < 700;
        
        return SingleChildScrollView(
          padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section
              isTablet
                  ? Row(
                      children: [
                        Expanded(
                          child: Text(
                            'subscriptions.my_subscriptions'.tr(),
                            style: AppTheme.headlineSmall.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: ElevatedButton.icon(
                            onPressed: _handleShowUpgradePlanDialog,
                            icon: const Icon(Icons.upgrade),
                            label: Text(
                              'subscriptions.upgrade_plan'.tr(),
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.success,
                              foregroundColor: AppTheme.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'subscriptions.my_subscriptions'.tr(),
                          style: AppTheme.headlineSmall.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _handleShowUpgradePlanDialog,
                            icon: const Icon(Icons.upgrade),
                            label: Text('subscriptions.upgrade_plan'.tr()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.success,
                              foregroundColor: AppTheme.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
              SizedBox(height: isSmallScreen ? 16 : 24),
              // Subscription cards with responsive spacing
              ..._subscriptions.map(
                (subscription) => Padding(
                  padding: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
                  child: _buildSubscriptionCard(subscription, isTablet),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubscriptionCard(
    Map<String, dynamic> subscription,
    bool isTablet,
  ) {
    final isCancelled =
        subscription['status']?.toString().toLowerCase() == 'cancelled';
    final packageId = subscription['package_id'] ?? 0;
    final canUpgrade = packageId >= 9 && packageId <= 12;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isCancelled ? Colors.grey.shade100 : AppTheme.white,
        ),
        child: Stack(
          children: [
          Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header section
                  isTablet
                      ? Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    subscription['package_name_ar'] ??
                                        subscription['package_name_en'] ??
                                        'Unknown Package',
                                    style: AppTheme.titleLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'subscriptions.status_label'
                                        .tr()
                                        .replaceAll(
                                          '{status}',
                                          subscription['status']?.toString() ??
                                              'subscriptions.unknown'.tr(),
                                        ),
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (canUpgrade && !isCancelled) ...[
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () =>
                                    _showUpgradeDialogForSubscription(
                                      subscription,
                                    ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: AppTheme.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                child: Text(
                                  'subscriptions.upgrade_add'.tr(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subscription['package_name_ar'] ??
                                  subscription['package_name_en'] ??
                                  'Unknown Package',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'subscriptions.status_label'.tr().replaceAll(
                                '{status}',
                                subscription['status']?.toString() ??
                                    'subscriptions.unknown'.tr(),
                              ),
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            if (canUpgrade && !isCancelled) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _showUpgradeDialogForSubscription(
                                        subscription,
                                      ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primary,
                                    foregroundColor: AppTheme.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                  child: Text('subscriptions.upgrade_add'.tr()),
                                ),
                              ),
                            ],
                          ],
                        ),
                  const SizedBox(height: 16),
                  // Stats section - wrapped in Flexible to prevent overflow
                  Flexible(
                    child: _buildSubscriptionStats(subscription),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionStats(Map<String, dynamic> subscription) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main stats grid with flexible layout
        LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > 600;
            final screenHeight = MediaQuery.of(context).size.height;
            final isSmallScreen = screenHeight < 700;
            
            return SizedBox(
              height: isTablet 
                  ? (isSmallScreen ? 80 : 120) 
                  : (isSmallScreen ? 60 : 100),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isTablet ? 4 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isTablet ? 3.0 : 3,
                children: [
                  _buildStatItem(
                    'subscriptions.max_products'.tr(),
                    '${subscription['max_products'] ?? 0}',
                  ),
                  _buildStatItem(
                    'subscriptions.products_used'.tr(),
                    '${subscription['products_used'] ?? 0}',
                  ),
                  _buildStatItem(
                    'subscriptions.days_left'.tr(),
                    '${subscription['days_left'] ?? '-'}',
                  ),
                  _buildStatItem(
                    'subscriptions.end_date'.tr(),
                    _formatDate(subscription['end_date']),
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // Progress bar for product usage
        if (subscription['max_products'] != null &&
            subscription['current_products'] != null) ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'subscriptions.product_usage'.tr(),
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value:
                          (subscription['current_products'] ?? 0) /
                          (subscription['max_products'] ?? 1),
                      backgroundColor: AppTheme.grey.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        (subscription['current_products'] ?? 0) >=
                                (subscription['max_products'] ?? 0)
                            ? AppTheme.error
                            : AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${subscription['current_products'] ?? 0}/${subscription['max_products'] ?? 0}',
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 16),

        // Additional subscription details with full information - wrapped in scrollable container
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'subscriptions.package_details'.tr(),
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Wrap details in a scrollable container to prevent overflow
              LayoutBuilder(
                builder: (context, constraints) {
                  final screenHeight = MediaQuery.of(context).size.height;
                  final isSmallScreen = screenHeight < 700;
                  final maxHeight = isSmallScreen ? 150.0 : 250.0;
                  
                  return ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxHeight),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildDetailRow(
                            'subscriptions.package_name'.tr(),
                            subscription['package_name_en'] ??
                                subscription['package_name'] ??
                                'Unknown',
                          ),
                          _buildDetailRow(
                            'subscriptions.subscription_id'.tr(),
                            subscription['subscription_id']?.toString() ?? 'N/A',
                          ),
                          _buildDetailRow(
                            'subscriptions.payment_status'.tr(),
                            subscription['payment_status']?.toString() ?? 'N/A',
                          ),
                          _buildDetailRow(
                            'subscriptions.amount_paid'.tr(),
                            '\$${_formatAmount(subscription['amount_paid'])}',
                          ),
                          _buildDetailRow(
                            'subscriptions.auto_renew'.tr(),
                            subscription['auto_renew'] == 1
                                ? 'subscriptions.yes'.tr()
                                : 'subscriptions.no'.tr(),
                          ),
                          _buildDetailRow(
                            'subscriptions.first_month_free'.tr(),
                            subscription['is_first_month_free'] == 1
                                ? 'subscriptions.yes'.tr()
                                : 'subscriptions.no'.tr(),
                          ),
                          if (subscription['start_date'] != null)
                            _buildDetailRow(
                              'subscriptions.start_date'.tr(),
                              _formatDate(subscription['start_date']),
                            ),
                          if (subscription['end_date'] != null)
                            _buildDetailRow(
                              'subscriptions.end_date'.tr(),
                              _formatDate(subscription['end_date']),
                            ),
                          if (subscription['created_at'] != null)
                            _buildDetailRow(
                              'subscriptions.created_at'.tr(),
                              _formatDate(subscription['created_at']),
                            ),
                          if (subscription['updated_at'] != null)
                            _buildDetailRow(
                              'subscriptions.updated_at'.tr(),
                              _formatDate(subscription['updated_at']),
                            ),
                          _buildDetailRow(
                            'subscriptions.vendor_type'.tr(),
                            subscription['vendor_type_name_en'] ??
                                subscription['vendor_type_name_ar'] ??
                                'N/A',
                          ),
                          _buildDetailRow(
                            'subscriptions.user_name'.tr(),
                            subscription['user_name'] ?? 'N/A',
                          ),
                          _buildDetailRow(
                            'subscriptions.user_email'.tr(),
                            subscription['user_email'] ?? 'N/A',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTheme.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showUpgradeDialogForSubscription(Map<String, dynamic> subscription) {
    setState(() {
      _selectedSubscription = subscription;
      _showUpgradeDialog = true;
      _numProductsController.clear();
      _upgradePreview = null;
    });
  }

  Future<void> _previewUpgrade() async {
    if (_selectedSubscription == null || _numProductsController.text.isEmpty) {
      return;
    }

    try {
      final payload = {
        'package_id': _selectedSubscription!['package_id'],
        'vendor_type_id': _selectedSubscription!['vendor_type_id'],
        'num_products': int.parse(_numProductsController.text),
        'payment_method': 'preview',
      };

      final result = await _subscriptionsService.subscribeToPackage(payload);

      setState(() {
        _upgradePreview = {
          'price': result['total_amount'],
          'end_date': result['subscription']?['end_date'],
        };
      });
    } catch (e) {
      setState(() {
        _upgradePreview = {'error': e.toString()};
      });
    }
  }

  Future<void> _confirmUpgrade() async {
    if (_selectedSubscription == null) return;

    try {
      final payload = {
        'package_id': _selectedSubscription!['package_id'],
        'vendor_type_id': _selectedSubscription!['vendor_type_id'],
        'num_products': int.parse(_numProductsController.text),
        'payment_method': 'upgrade',
      };

      await _subscriptionsService.subscribeToPackage(payload);

      setState(() {
        _showUpgradeDialog = false;
        _selectedSubscription = null;
        _numProductsController.clear();
        _upgradePreview = null;
      });

      await _loadSubscriptionData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully upgraded subscription'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upgrade: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _confirmUpgradePlan() async {
                    if (_selectedPackageId == null || _selectedDuration == null) return;

    setState(() {
      _upgradePlanLoading = true;
      _upgradePlanError = null;
    });

    try {
      int durationMonths = 1;
      int? durationWeeks;

      switch (_selectedDuration) {
        case '2w':
          durationMonths = 0;
          durationWeeks = 2;
          break;
        case '1m':
          durationMonths = 1;
          break;
        case '3m':
          durationMonths = 3;
          break;
        case '6m':
          durationMonths = 6;
          break;
      }

      // Get vendor type ID based on role
      final roleId = await _getVendorRoleId();
      final vendorTypeId = _getVendorTypeId(roleId);

      // Get the selected package to get its max_products value
                  final selectedPackage = _availablePackages.firstWhere(
        (package) => package['package_id'] == _selectedPackageId,
        orElse: () => {'max_products': 1},
      );
      
      // Use the package's max_products value for Seller packages
      // For Real Estate packages, use 1 (as they only allow 1 property)
      final numProducts = vendorTypeId == 2 ? 1 : (selectedPackage['max_products'] ?? 1);
      
                              final payload = {
        'package_id': _selectedPackageId,
        'vendor_type_id': vendorTypeId,
        'duration_months': durationMonths,
        if (durationWeeks != null) 'duration_weeks': durationWeeks,
        'num_products': numProducts,
        'payment_method': 'upgrade_plan',
        'force_upgrade': true,
      };

            // Make API call to subscribe to package
      await _subscriptionsService.subscribeToPackage(payload);

      setState(() {
        _showUpgradePlanDialog = false;
        _selectedPackageId = null;
        _selectedDuration = null;
        _upgradePlanLoading = false;
      });

      // Reload subscription data
      await _loadSubscriptionData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('subscriptions.upgrade_success'.tr()),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _upgradePlanError = e.toString();
        _upgradePlanLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'subscriptions.upgrade_error'.tr().replaceAll(
                '{error}',
                e.toString(),
              ),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  // Professional upgrade plan dialog similar to web version
  Widget _buildUpgradePlanDialog() {
    return FutureBuilder<int>(
      future: _getVendorRoleId(),
      builder: (context, snapshot) {
        final roleId = snapshot.data ?? 3; // Default to Seller if loading
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero, // Make dialog full screen
      child: Container(
        width: double.infinity,
        height: double.infinity,
        constraints: BoxConstraints(
          maxWidth: mediaQuery.size.width,
          maxHeight: mediaQuery.size.height,
        ),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.upgrade, color: AppTheme.white, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'subscriptions.upgrade_plan'.tr(),
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _showUpgradePlanDialog = false;
                          _selectedPackageId = null;
                          _selectedDuration = null;
                          _upgradePlanError = null;
                        });
                      },
                      icon: Icon(Icons.close, color: AppTheme.white),
                    ),
                  ],
                ),
              ),

              // Warning Banner
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.amber[700],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'subscriptions.upgrade_warning'.tr(),
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber[700],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'subscriptions.upgrade_warning_text'.tr(),
                            style: AppTheme.bodySmall.copyWith(
                              color: Colors.amber[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Package Selection
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'subscriptions.select_new_package'.tr(),
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                                        // Enhanced Package Grid from API
                    if (_availablePackages.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.place ,
                                size: 48,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'subscriptions.no_packages_available'.tr(),
                                style: AppTheme.titleMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isTablet ? 2 : 1,
                          childAspectRatio: isTablet ? 1.8 : 1.0,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _availablePackages.length,
                        itemBuilder: (context, index) {
                          final package = _availablePackages[index];
                          final packageId = package['package_id'] as int;
                          final isSelected = _selectedPackageId == packageId;
                          
                          // Get localized name based on current locale
                          final currentLocale = context.locale.languageCode;
                          final packageName = currentLocale == 'ar' 
                              ? (package['name_ar'] ?? package['name_en'] ?? 'Unknown')
                              : (package['name_en'] ?? package['name_ar'] ?? 'Unknown');
                          
                          final packageDescription = currentLocale == 'ar'
                              ? (package['description_ar'] ?? package['description_en'] ?? '')
                              : (package['description_en'] ?? package['description_ar'] ?? '');
                          
                          final packageFeatures = currentLocale == 'ar'
                              ? (package['features_ar'] ?? package['features_en'] ?? '')
                              : (package['features_en'] ?? package['features_ar'] ?? '');

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPackageId = packageId;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primary.withOpacity(0.1)
                                    : AppTheme.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primary
                                      : Colors.grey.withOpacity(0.3),
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primary.withOpacity(
                                            0.2,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header with name and selection indicator
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            packageName,
                                            style: AppTheme.titleMedium.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: isSelected
                                                  ? AppTheme.primary
                                                  : AppTheme.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (isSelected)
                                          Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primary,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              color: AppTheme.white,
                                              size: 16,
                                            ),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    // Description
                                    if (packageDescription.isNotEmpty) ...[
                                      Text(
                                        packageDescription,
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.textSecondary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 12),
                                    ],

                                    // Price section
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${_formatAmount(package['price'])} ${'products.currency_symbol'.tr()}',
                                          style: AppTheme.titleLarge.copyWith(
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 2,
                                          ),
                                          child: Text(
                                            'subscriptions.per_month'.tr(),
                                            style: AppTheme.bodySmall.copyWith(
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    // Package details
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.inventory_2,
                                          size: 14,
                                          color: AppTheme.textSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'subscriptions.up_to_products'.tr().replaceAll(
                                            '{count}',
                                            '${package['max_products'] ?? 0}',
                                          ),
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Icon(
                                          Icons.percent,
                                          size: 14,
                                          color: AppTheme.textSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'subscriptions.commission_rate'.tr().replaceAll(
                                            '{rate}',
                                            '${package['commission_rate'] ?? 0}',
                                          ),
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    // Features section
                                    if (packageFeatures.isNotEmpty) ...[
                                      Text(
                                        'subscriptions.features'.tr(),
                                        style: AppTheme.bodyMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Expanded(
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: packageFeatures.split('\n').length,
                                          itemBuilder: (context, featureIndex) {
                                            final feature = packageFeatures.split('\n')[featureIndex];
                                            if (feature.trim().isEmpty) return const SizedBox.shrink();
                                            
                                            return Padding(
                                              padding: const EdgeInsets.symmetric(
                                                vertical: 2,
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Icon(
                                                    Icons.check_circle,
                                                    size: 14,
                                                    color: AppTheme.success,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Flexible(
                                                    child: Text(
                                                      feature.trim(),
                                                      style: AppTheme.bodySmall
                                                          .copyWith(
                                                            color: AppTheme
                                                                .textSecondary,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Duration Selection
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'subscriptions.select_duration'.tr(),
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        // Show 2 weeks option only for Real Estate (role_id 4)
                        if (roleId == 4)
                          _buildDurationButton(
                            '2w',
                            'subscriptions.2_weeks'.tr(),
                          ),
                        _buildDurationButton(
                          '1m',
                          'subscriptions.1_month'.tr(),
                        ),
                        _buildDurationButton(
                          '3m',
                          'subscriptions.3_months'.tr(),
                        ),
                        _buildDurationButton(
                          '6m',
                          'subscriptions.6_months'.tr(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Price Calculation
              if (_selectedPackageId != null && _selectedDuration != null) ...[
                const SizedBox(height: 24),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'subscriptions.price_to_pay'.tr(),
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_calculateTotalPrice().toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Error Message
              if (_upgradePlanError != null) ...[
                const SizedBox(height: 16),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _upgradePlanError!,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Action Buttons
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _upgradePlanLoading
                            ? null
                            : () {
                                setState(() {
                                  _showUpgradePlanDialog = false;
                                  _selectedPackageId = null;
                                  _selectedDuration = null;
                                  _upgradePlanError = null;
                                });
                              },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'common.cancel'.tr(),
                          style: AppTheme.titleMedium,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            _upgradePlanLoading ||
                                _selectedPackageId == null ||
                                _selectedDuration == null
                            ? null
                            : _confirmUpgradePlan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: AppTheme.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _upgradePlanLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'subscriptions.confirm_upgrade_plan'.tr(),
                                    style: AppTheme.titleMedium.copyWith(
                                      color: AppTheme.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  // Helper method to build duration buttons
  Widget _buildDurationButton(String duration, String label) {
    final isSelected = _selectedDuration == duration;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDuration = duration;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            color: isSelected ? AppTheme.white : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Helper method to get vendor role ID from user data
  Future<int> _getVendorRoleId() async {
    try {
      final userData = await _authService.getUserData();
      if (userData != null && userData['role_id'] != null) {
        return userData['role_id'] as int;
      }
      
      // Fallback: try to get from API
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null && currentUser['role_id'] != null) {
        return currentUser['role_id'] as int;
      }
      
      // Default fallback
      return 3; // Seller (role_id 3)
    } catch (e) {
            return 3; // Default to Seller
    }
  }

  // Helper method to map role ID to vendor type ID
  int _getVendorTypeId(int roleId) {
    switch (roleId) {
      case 3: // Seller
        return 1; // Seller vendor type
      case 4: // Real Estate Agent
        return 2; // Real Estate vendor type
      case 5: // Factory Owner
        return 3; // Factory vendor type
      default:
        return 1; // Default to Seller
    }
  }

  // Helper method to calculate total price from API data
  double _calculateTotalPrice() {
    if (_selectedPackageId == null || _selectedDuration == null) return 0.0;

    // Find the selected package from API data
    final selectedPackage = _availablePackages.firstWhere(
      (package) => package['package_id'] == _selectedPackageId,
      orElse: () => {'price': 0.0, 'price_2weeks': 0.0},
    );

    final basePrice = _parsePrice(selectedPackage['price']);
    final price2Weeks = _parsePrice(selectedPackage['price_2weeks']);

    switch (_selectedDuration!) {
      case '2w':
        return price2Weeks > 0 ? price2Weeks : (basePrice / 2);
      case '1m':
        return basePrice;
      case '3m':
        return basePrice * 3;
      case '6m':
        return basePrice * 6;
      default:
        return basePrice;
    }
  }

  // Helper method to get package features from API data
  String _getPackageFeaturesFromApi(Map<String, dynamic> package) {
    final currentLocale = context.locale.languageCode;
    return currentLocale == 'ar'
        ? (package['features_ar'] ?? package['features_en'] ?? '')
        : (package['features_en'] ?? package['features_ar'] ?? '');
  }

  // Helper method to get package limits
  List<String> _getPackageLimits(int packageIndex) {
    switch (packageIndex) {
      case 0: // Basic
        return [
          'subscriptions.limit_basic_products'.tr(),
          'subscriptions.limit_basic_storage'.tr(),
        ];
      case 1: // Standard
        return [
          'subscriptions.limit_standard_products'.tr(),
          'subscriptions.limit_standard_storage'.tr(),
        ];
      case 2: // Premium
        return ['subscriptions.limit_premium_products'.tr()];
      case 3: // Professional
        return ['subscriptions.limit_professional_none'.tr()];
      default:
        return [];
    }
  }

  // Helper method to safely parse price from various formats
  static double _parsePrice(dynamic price) {
    if (price == null) return 0.0;

    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) {
      try {
        return double.parse(price);
      } catch (e) {
                return 0.0;
      }
    }

    return 0.0;
  }

  Widget _buildAvailablePackagesSection(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Packages',
          style: AppTheme.headlineSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (_availablePackages.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'No subscription packages available',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isTablet ? 3 : 1,
              childAspectRatio: isTablet ? 1.2 : 1.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _availablePackages.length,
            itemBuilder: (context, index) {
              final package = _availablePackages[index];
              return _buildPackageCard(package);
            },
          ),
      ],
    );
  }

  Widget _buildPackageCard(Map<String, dynamic> package) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    package['name'] ?? 'Unknown',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                if (package['is_popular'] == true)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.success,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'subscriptions.popular'.tr(),
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            // Description
            if (package['description'] != null &&
                package['description'].toString().isNotEmpty)
              Text(
                package['description'] ?? '',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),

            const SizedBox(height: 16),

            // Price section
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_formatAmount(package['price'])} ${'products.currency_symbol'.tr()}',
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    'subscriptions.per_month'.tr(),
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Product limit
            Row(
              children: [
                Icon(
                  Icons.inventory_2,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'subscriptions.up_to_products'.tr().replaceAll(
                    '{count}',
                    '${package['max_products'] ?? 0}',
                  ),
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Features section
            if (package['features'] != null &&
                (package['features'] as List).isNotEmpty) ...[
              Text(
                'subscriptions.features'.tr(),
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: (package['features'] as List).length,
                  itemBuilder: (context, index) {
                    final feature = package['features'][index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 14,
                            color: AppTheme.success,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              feature.toString(),
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Subscribe button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _subscribeToPackage(package);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'subscriptions.subscribe_now'.tr(),
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.month}/${date.day}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '0.00';
    
    if (amount is String) {
      try {
        final doubleValue = double.parse(amount);
        return doubleValue.toStringAsFixed(2);
      } catch (e) {
        return '0.00';
      }
    } else if (amount is num) {
      return amount.toStringAsFixed(2);
    }
    
    return '0.00';
  }

  Future<void> _subscribeToPackage(Map<String, dynamic> package) async {
    try {
            // Get vendor type ID based on role
      final roleId = await _getVendorRoleId();
      final vendorTypeId = _getVendorTypeId(roleId);

      // Ensure we use the package's max_products value
      final maxProducts = package['max_products'] ?? 1;
                  // For Seller packages, use the package's max_products value
      // For Real Estate packages, use 1 (as they only allow 1 property)
      final numProducts = vendorTypeId == 2 ? 1 : maxProducts;
            final payload = {
        'package_id': package['package_id'],
        'vendor_type_id': vendorTypeId,
        'duration_months': 1, // 1 month default
        'num_products': numProducts,
        'payment_method': 'upgrade_plan',
        'force_upgrade': true,
      };

                                    final result = await _subscriptionsService.subscribeToPackage(payload);
      
            // Close dialog
      setState(() {
        _showUpgradePlanDialog = false;
      });

      // Reload data after successful subscription
      await _loadSubscriptionData();
      await _loadAvailablePackages();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('subscriptions.subscription_successful'.tr()),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
            if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('subscriptions.subscription_failed'.tr()),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }
}
