import 'package:ecommerce_mobile/core/models/product_model.dart';
import 'package:ecommerce_mobile/presentation/blocs/products_bloc.dart';
import 'package:ecommerce_mobile/presentation/services/dashboard_service.dart';
import 'package:ecommerce_mobile/presentation/services/products_service.dart';
import 'package:ecommerce_mobile/presentation/widgets/empty_state_widget.dart';
import 'package:ecommerce_mobile/presentation/widgets/enhanced_product_card.dart';
import 'package:ecommerce_mobile/presentation/widgets/loading_widget.dart';
import 'package:ecommerce_mobile/presentation/widgets/product_add_modal.dart';
import 'package:ecommerce_mobile/presentation/widgets/product_edit_modal.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';


class EnhancedProductsScreen extends StatefulWidget {
  const EnhancedProductsScreen({super.key});

  @override
  State<EnhancedProductsScreen> createState() => _EnhancedProductsScreenState();
}

class _EnhancedProductsScreenState extends State<EnhancedProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ProductsService _productsService = ProductsService();

  String _searchQuery = '';

  // Modal states
  bool _isAddModalOpen = false;
  bool _isEditModalOpen = false;
  ProductModel? _selectedProduct;

  // Subscription dialog states
  bool _showSubscriptionDialog = false;
  Map<String, dynamic>? _subscriptionData;

  // Product limit states
  bool _showProductLimitWarning = false;
  int _maxProducts = 0;
  int _currentProducts = 0;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _checkSubscriptionStatus();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductsBloc>().add(const LoadMoreProducts());
    }
  }

  void _onSearch() {
    setState(() {
      _searchQuery = _searchController.text;
    });
    context.read<ProductsBloc>().add(SearchProducts(_searchController.text));
  }

  void _onRefresh() {
    context.read<ProductsBloc>().add(const RefreshProducts());
    _checkSubscriptionStatus(); // Refresh subscription status as well
  }

  void _loadProducts() {
    context.read<ProductsBloc>().add(const LoadProducts());
  }

  Future<void> _checkSubscriptionStatus() async {
    try {
      final dashboardService = DashboardService();
      final analytics = await dashboardService.getVendorAnalytics();

            if (analytics['vendor'] != null) {
        final vendorData = analytics['vendor'] as Map<String, dynamic>;
        final subscriptionStatus =
            vendorData['subscription_status']?.toString().toLowerCase() ??
            'inactive';
        final subscriptionEnd =
            vendorData['subscription_end']?.toString() ?? '';
        final packageName =
            vendorData['package_name']?.toString() ?? 'Unknown Plan';
        final packagePrice = vendorData['package_price']?.toString() ?? '0';
        final maxProducts = vendorData['max_products'] ?? 0;
        final currentProducts = vendorData['total_products'] ?? 0;


        // Check if subscription is active
        final hasValidSubscription = subscriptionStatus == 'active';

        // Check if product limit is reached
        final isProductLimitReached = currentProducts >= maxProducts;


        // Check if widget is still mounted before calling setState
        if (!mounted) return;

        if (!hasValidSubscription) {
          setState(() {
            _showSubscriptionDialog = true;
            _subscriptionData = {
              'status': subscriptionStatus,
              'end_date': subscriptionEnd,
              'package_name': packageName,
              'package_price': packagePrice,
              'max_products': maxProducts,
              'products_used': currentProducts,
            };
            _showProductLimitWarning = false;
          });
        } else {
          // Subscription is active, check product limit
          setState(() {
            _showSubscriptionDialog = false;
            _subscriptionData = null;
            _showProductLimitWarning = isProductLimitReached;
            _maxProducts = maxProducts;
            _currentProducts = currentProducts;
          });
        }
      }
    } catch (e) {
            // Don't show dialog on error, assume subscription is valid
      if (mounted) {
        setState(() {
          _showSubscriptionDialog = false;
          _subscriptionData = null;
          _showProductLimitWarning = false;
        });
      }
    }
  }

  void _onViewProduct(ProductModel product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'products.viewing'.tr().replaceAll('{name}', product.name),
        ),
        backgroundColor: AppTheme.info,
      ),
    );
  }

  void _onEditProduct(ProductModel product) {
    setState(() {
      _selectedProduct = product;
      _isEditModalOpen = true;
    });
  }

  void _onDeleteProduct(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('products.delete_confirm_title'.tr()),
        content: Text(
          'products.delete_confirm_message'.tr().replaceAll(
            '{name}',
            product.name,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<ProductsBloc>().add(
                DeleteProduct(product.id.toString()),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: Text('common.delete'.tr()),
          ),
        ],
      ),
    );
  }

  void _onRestoreProduct(ProductModel product) {
    context.read<ProductsBloc>().add(RestoreProduct(product.id.toString()));
  }

  void _onAddProduct() {
    setState(() {
      _isAddModalOpen = true;
    });
  }

  void _onSaveProduct(ProductModel product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('products.save_success'.tr()),
        backgroundColor: AppTheme.success,
      ),
    );
    // Refresh the products list after saving
    _loadProducts();
    _checkSubscriptionStatus();
  }

  void _onCloseAddModal() {
    setState(() {
      _isAddModalOpen = false;
    });
  }

  void _onCloseEditModal() {
    setState(() {
      _isEditModalOpen = false;
      _selectedProduct = null;
    });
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
            title: Text('products.title'.tr()),
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: _showProductLimitWarning ? null : _onAddProduct,
                tooltip: _showProductLimitWarning
                    ? 'products.product_limit_reached'.tr()
                    : 'products.add_product'.tr(),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _onRefresh,
                tooltip: 'common.refresh'.tr(),
              ),
            ],
          ),
          body: BlocBuilder<ProductsBloc, ProductsState>(
            builder: (context, state) {
              return Column(
                children: [
                  // Product limit warning
                  if (_showProductLimitWarning) _buildProductLimitWarning(),

                  // Controls
                  _buildControls(isTablet),

                  // Products List
                  Expanded(
                    child: state is ProductsLoading
                        ? const LoadingWidget()
                        : state is ProductsLoaded && state.products.isEmpty
                        ? EmptyStateWidget(
                            icon: Icons.inventory_2_outlined,
                            title: 'products.no_products_found'.tr(),
                            subtitle: 'products.no_products_subtitle'.tr(),
                          )
                        : state is ProductsLoaded
                        ? RefreshIndicator(
                            onRefresh: () async => _onRefresh(),
                            child: _buildProductsList(
                              state.products,
                              state.hasMore,
                            ),
                          )
                        : state is ProductsError
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: AppTheme.error,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'products.error_title'.tr(),
                                  style: AppTheme.titleLarge.copyWith(
                                    color: AppTheme.error,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.message,
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _loadProducts,
                                  child: Text('products.retry'.tr()),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showProductLimitWarning ? null : _onAddProduct,
            backgroundColor: _showProductLimitWarning
                ? AppTheme.grey
                : AppTheme.primary,
            foregroundColor: AppTheme.white,
            child: const Icon(Icons.add),
          ),
        ),

        // Show subscription dialog if needed
        if (_showSubscriptionDialog) _buildSubscriptionDialog(),

        // Show add product modal
        if (_isAddModalOpen)
          ProductAddModal(
            isOpen: _isAddModalOpen,
            onClose: _onCloseAddModal,
            onSave: _onSaveProduct,
            isLoading: false,
          ),

        // Show edit product modal
        if (_isEditModalOpen && _selectedProduct != null)
          ProductEditModal(
            product: _selectedProduct!,
            isOpen: _isEditModalOpen,
            onClose: _onCloseEditModal,
            onSave: _onSaveProduct,
            isLoading: false,
          ),
      ],
    );
  }

  Widget _buildControls(bool isTablet) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: isTablet
          ? Row(children: [Expanded(flex: 3, child: _buildSearchField())])
          : Column(children: [ const SizedBox(height: 12),_buildSearchField(), const SizedBox(height: 12)]),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'products.search_hint'.tr(),
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _onSearch();
                },
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: AppTheme.white,
      ),
      onSubmitted: (_) => _onSearch(),
    );
  }

  Widget _buildProductsList(List<ProductModel> products, bool hasMore) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: products.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == products.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final product = products[index];
        return EnhancedProductCard(
          product: product,
          showDeleted: false,
          canManageProducts:
              !_showSubscriptionDialog, // Based on subscription status
          onView: () => _onViewProduct(product),
          onEdit: () => _onEditProduct(product),
          onDelete: () => _onDeleteProduct(product),
          onRestore: () => _onRestoreProduct(product),
        );
      },
    );
  }

  // Subscription dialog that cannot be closed by user
  Widget _buildSubscriptionDialog() {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;

    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Container(
          width: isTablet ? 600 : mediaQuery.size.width * 0.9,
          constraints: BoxConstraints(
            maxHeight: isTablet ? 500 : mediaQuery.size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.error,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.white,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'products.subscription_required'.tr(),
                        style: AppTheme.titleLarge.copyWith(
                          color: AppTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Warning message
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.amber.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.amber[700],
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'products.subscription_expired_message'.tr(),
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.amber[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Current subscription info
                      if (_subscriptionData != null) ...[
                        Text(
                          'products.current_subscription'.tr(),
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSubscriptionInfoCard(),
                        const SizedBox(height: 24),
                      ],

                      // Features list
                      Text(
                        'products.subscription_features'.tr(),
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildFeaturesList(),

                      const SizedBox(height: 24),

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                // Navigate to subscriptions screen
                                Navigator.pushNamed(context, '/subscriptions');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                foregroundColor: AppTheme.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.subscriptions, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'products.upgrade_subscription'.tr(),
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubscriptionInfoCard() {
    if (_subscriptionData == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.subscriptions, color: AppTheme.primary, size: 20),
                const SizedBox(width: 12),
                Text(
                  _subscriptionData!['package_name'] ?? 'Unknown Plan',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'products.status'.tr(),
              _subscriptionData!['status'] ?? 'Unknown',
            ),
            _buildInfoRow(
              'products.end_date'.tr(),
              _subscriptionData!['end_date'] ?? 'Unknown',
            ),
            _buildInfoRow(
              'products.max_products'.tr(),
              '${_subscriptionData!['max_products'] ?? 0}',
            ),
            _buildInfoRow(
              'products.products_used'.tr(),
              '${_subscriptionData!['products_used'] ?? 0}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      'products.feature_unlimited_products'.tr(),
      'products.feature_priority_support'.tr(),
      'products.feature_advanced_analytics'.tr(),
      'products.feature_custom_branding'.tr(),
    ];

    return Column(
      children: features
          .map(
            (feature) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppTheme.success, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(feature, style: AppTheme.bodyMedium)),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildProductLimitWarning() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange[700],
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'products.product_limit_reached'.tr(),
                  style: AppTheme.titleMedium.copyWith(
                    color: Colors.orange[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'products.product_limit_message'
                      .tr()
                      .replaceAll('{current}', '$_currentProducts')
                      .replaceAll('{max}', '$_maxProducts'),
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.orange[600],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/subscriptions');
            },
            child: Text(
              'products.upgrade_plan'.tr(),
              style: AppTheme.bodyMedium.copyWith(
                color: Colors.orange[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
