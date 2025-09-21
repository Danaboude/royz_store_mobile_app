import 'package:ecommerce_mobile/presentation/blocs/orders_bloc.dart';
import 'package:ecommerce_mobile/presentation/models/order_model.dart';
import 'package:ecommerce_mobile/presentation/services/orders_service.dart';
import 'package:ecommerce_mobile/presentation/widgets/empty_state_widget.dart';
import 'package:ecommerce_mobile/presentation/widgets/loading_widget.dart';
import 'package:ecommerce_mobile/presentation/widgets/order_card.dart';
import 'package:ecommerce_mobile/presentation/widgets/order_filter_bottom_sheet.dart';
import 'package:ecommerce_mobile/presentation/widgets/order_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../../core/theme/app_theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final OrdersService _ordersService = OrdersService();
  int _currentIndex = 0;
  bool _isDisposed = false;

  // Bulk selection state
  Set<String> _selectedOrderIds = {};
  bool _selectAll = false;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<OrdersBloc>().add(const LoadMoreOrders());
    }
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      context.read<OrdersBloc>().add(const LoadOrders());
    } else {
      context.read<OrdersBloc>().add(SearchOrders(query));
    }
  }

  void _onFilterChanged(OrderFilter filter) {
    context.read<OrdersBloc>().add(FilterOrders(filter));
  }

  void _onRefresh() {
    context.read<OrdersBloc>().add(const RefreshOrders());
  }

  void _loadOrders() {
    context.read<OrdersBloc>().add(const LoadOrders());
  }

  void _onOrderSelected(String orderId, bool selected) {
    setState(() {
      if (selected) {
        _selectedOrderIds.add(orderId);
      } else {
        _selectedOrderIds.remove(orderId);
      }
      _updateSelectAllState();
    });
  }

  void _onSelectAll(bool selected) {
    setState(() {
      _selectAll = selected;
      if (selected) {
        final currentState = context.read<OrdersBloc>().state;
        if (currentState is OrdersLoaded) {
          _selectedOrderIds = currentState.orders
              .map((order) => order.id)
              .toSet();
        }
      } else {
        _selectedOrderIds.clear();
      }
    });
  }

  void _updateSelectAllState() {
    final currentState = context.read<OrdersBloc>().state;
    if (currentState is OrdersLoaded) {
      setState(() {
        _selectAll =
            _selectedOrderIds.length == currentState.orders.length &&
            currentState.orders.isNotEmpty;
      });
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedOrderIds.clear();
      _selectAll = false;
    });
  }

  Future<void> _bulkUpdateStatus(OrderStatus status) async {
    if (_selectedOrderIds.isEmpty) return;

    // Only allow processing status for bulk updates
    if (status != OrderStatus.processing) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('orders.only_processing_allowed_bulk'.tr()),
            backgroundColor: AppTheme.warning,
          ),
        );
      }
      return;
    }

    try {
      await _ordersService.bulkUpdateVendorOrderStatus(
        orderIds: _selectedOrderIds.toList(),
        status: status.name,
      );

      _clearSelection();
      _loadOrders();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'orders.bulk_update_success'.tr().replaceAll(
                '{count}',
                _selectedOrderIds.length.toString(),
              ),
            ),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
            // Parse the error message to show a more user-friendly message
      String errorMessage = 'orders.bulk_update_error'.tr().replaceAll('{error}', e.toString());
      
      if (e.toString().contains('Vendors can only change orders from pending to processing status')) {
        errorMessage = 'orders.only_pending_can_update_bulk'.tr();
      } else if (e.toString().contains('400')) {
        errorMessage = 'orders.invalid_status_change_bulk'.tr();
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;
    final isLandscape = mediaQuery.orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('orders.title'.tr()),
        backgroundColor: AppTheme.primary,
        foregroundColor: AppTheme.white,
        elevation: 0,
        actions: [
          if (_selectedOrderIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearSelection,
              tooltip: 'orders.clear_selection'.tr(),
            ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _onRefresh),
        ],
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          return Column(
            children: [
              // Search Bar
              Container(
                padding: EdgeInsets.all(mediaQuery.size.width * 0.04),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'orders.search_hint'.tr(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppTheme.white,
                  ),
                ),
              ),

              // Bulk Actions Bar
              if (_selectedOrderIds.isNotEmpty) _buildBulkActionsBar(),

              // Orders List
              Expanded(
                child: state is OrdersLoading
                    ? const LoadingWidget()
                    : state is OrdersLoaded && state.orders.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.shopping_cart_outlined,
                        title: 'orders.empty_title'.tr(),
                        subtitle: 'orders.empty_subtitle'.tr(),
                      )
                    : state is OrdersLoaded
                    ? RefreshIndicator(
                        onRefresh: () async => _onRefresh(),
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.all(mediaQuery.size.width * 0.04),
                          itemCount: state.orders.length,
                          itemBuilder: (context, index) {
                            final order = state.orders[index];
                            final isSelected = _selectedOrderIds.contains(
                              order.id,
                            );

                            return OrderCard(
                              order: order,
                              isSelected: isSelected,
                              onSelectionChanged: (selected) =>
                                  _onOrderSelected(order.id, selected ?? false),
                              onTap: () => _showOrderDetails(context, order),
                              onStatusUpdate: (status) async =>
                                  await _updateOrderStatus(order.id, status),
                            );
                          },
                        ),
                      )
                    : state is OrdersError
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
                              'orders.error_title'.tr(),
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
                              onPressed: _loadOrders,
                              child: Text('orders.retry'.tr()),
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
    );
  }

  Widget _buildBulkActionsBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(
            'orders.selected_count'.tr().replaceAll(
              '{count}',
              _selectedOrderIds.length.toString(),
            ),
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
          const Spacer(),
          PopupMenuButton<OrderStatus>(
            onSelected: _bulkUpdateStatus,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: OrderStatus.processing,
                child: Text('orders.mark_processing'.tr()),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.update, color: AppTheme.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'orders.update_status'.tr(),
                    style: AppTheme.bodySmall.copyWith(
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
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          OrderFilterBottomSheet(onFilterChanged: _onFilterChanged),
    );
  }

  void _showOrderDetails(BuildContext context, Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          OrderDetailsBottomSheet(order: order, ordersService: _ordersService),
    );
  }

  Future<void> _updateOrderStatus(String orderId, OrderStatus status) async {
    // Only allow processing status for individual updates
    if (status != OrderStatus.processing) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('orders.only_processing_allowed'.tr()),
            backgroundColor: AppTheme.warning,
          ),
        );
      }
      return;
    }

    try {
      await _ordersService.updateOrderStatus(orderId, status.name);

      // Refresh the orders list
      _loadOrders();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('orders.order_status_updated'.tr()),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
            // Parse the error message to show a more user-friendly message
      String errorMessage = 'orders.failed_to_update_status'.tr().replaceAll('{error}', e.toString());
      
      if (e.toString().contains('Vendors can only change orders from pending to processing status')) {
        errorMessage = 'orders.only_pending_can_update'.tr();
      } else if (e.toString().contains('400')) {
        errorMessage = 'orders.invalid_status_change'.tr();
      }
      
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }
}

class OrderDetailsBottomSheet extends StatelessWidget {
  final Order order;
  final OrdersService ordersService;

  const OrderDetailsBottomSheet({
    super.key,
    required this.order,
    required this.ordersService,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Container(
      height: mediaQuery.size.height * 0.8,
      decoration: const BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textSecondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'orders.order_details'.tr(),
                  style: AppTheme.headlineSmall,
                ),
                const Spacer(),
                OrderStatusChip(status: order.status),
              ],
            ),
          ),

          const Divider(),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderInfo(),
                  const SizedBox(height: 16),
                  _buildCustomerInfo(),
                  const SizedBox(height: 16),
                  _buildItemsList(),
                  const SizedBox(height: 16),
                  _buildTotalInfo(),
                ],
              ),
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('orders.close'.tr()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatus(context),
                    child: Text('orders.update_status'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('orders.order_information'.tr(), style: AppTheme.titleLarge),
            const SizedBox(height: 8),
            _buildInfoRow('orders.order_id'.tr(), order.id),
            _buildInfoRow(
              'orders.order_date'.tr(),
              '${order.createdAt.month}/${order.createdAt.day}/${order.createdAt.year}',
            ),
            _buildInfoRow('orders.payment_method'.tr(), order.paymentMethod),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'orders.customer_information'.tr(),
              style: AppTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildInfoRow('orders.customer_name'.tr(), order.customerName),
            _buildInfoRow('orders.customer_phone'.tr(), order.customerPhone),
            _buildInfoRow(
              'orders.delivery_address'.tr(),
              order.deliveryAddress,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('orders.items'.tr(), style: AppTheme.titleLarge),
            const SizedBox(height: 8),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text(item.name)),
                    Expanded(
                      child: Text(
                        '${item.quantity}x',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${item.price.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('orders.total'.tr(), style: AppTheme.titleLarge),
            const SizedBox(height: 8),
            _buildInfoRow(
              'orders.subtotal'.tr(),
              '${order.subtotal.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
            ),
            _buildInfoRow(
              'orders.delivery_fee'.tr(),
              '${order.deliveryFee.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
            ),
            _buildInfoRow(
              'orders.tax'.tr(),
              '${order.tax.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
            ),
            const Divider(),
            _buildInfoRow(
              'orders.total_amount'.tr(),
              '${order.total.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: isTotal ? AppTheme.titleLarge : AppTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: isTotal ? AppTheme.titleLarge : AppTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  void _updateStatus(BuildContext context) {
    // Only allow status update if order is pending
    if (order.status != OrderStatus.pending) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('orders.only_pending_can_update'.tr()),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }

    // Show confirmation dialog for processing status
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('orders.start_processing_order'.tr()),
        content: Text('orders.start_processing_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('common.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Update order status to processing
              try {
                await ordersService.updateOrderStatus(order.id, 'processing');

                // Show success message
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('orders.order_status_updated'.tr()),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              } catch (e) {
                                // Parse the error message to show a more user-friendly message
                String errorMessage = 'orders.failed_to_update_status'.tr().replaceAll('{error}', e.toString());
                
                if (e.toString().contains('Vendors can only change orders from pending to processing status')) {
                  errorMessage = 'orders.only_pending_can_update'.tr();
                } else if (e.toString().contains('400')) {
                  errorMessage = 'orders.invalid_status_change'.tr();
                }
                
                // Show error message
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(errorMessage),
                      backgroundColor: AppTheme.error,
                    ),
                  );
                }
              }
            },
            child: Text('orders.start_processing'.tr()),
          ),
        ],
      ),
    );
  }
}
