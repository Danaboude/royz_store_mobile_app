import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/payment_model.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../services/payments_service.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final PaymentsService _paymentsService = PaymentsService();
  String _selectedStatus = 'all';
  String _searchQuery = '';
  
  // State variables
  List<PaymentModel> _payments = [];
  bool _isLoading = false;
  bool _hasMore = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadPayments();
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
      _loadMorePayments();
    }
  }

  void _onSearch() {
    setState(() {
      _searchQuery = _searchController.text;
      _currentPage = 1;
    });
    _loadPayments();
  }

  void _onStatusChanged(String status) {
    setState(() {
      _selectedStatus = status;
      _currentPage = 1;
    });
    _loadPayments();
  }

  void _onRefresh() {
    setState(() {
      _currentPage = 1;
    });
    _loadPayments();
  }

  void _loadMorePayments() {
    if (!_isLoading && _hasMore) {
      setState(() {
        _currentPage++;
      });
      _loadPayments(isLoadMore: true);
    }
  }

  void _loadPayments({bool isLoadMore = false}) async {
    if (!isLoadMore) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await _paymentsService.getVendorPayments(
        page: _currentPage,
        limit: 20,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        status: _selectedStatus != 'all' ? _selectedStatus : null,
      );

      final paymentsData = result['payments'] as List<dynamic>;
      final newPayments = paymentsData
          .map((paymentData) => PaymentModel.fromJson(paymentData as Map<String, dynamic>))
          .toList();

      setState(() {
        if (isLoadMore) {
          _payments.addAll(newPayments);
        } else {
          _payments = newPayments;
        }
        _total = result['total'] ?? 0;
        _currentPage = result['page'] ?? 1;
        _totalPages = result['totalPages'] ?? 1;
        _hasMore = _currentPage < _totalPages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onExport() async {
    // Check permissions first
    try {
      final hasPermission = await _paymentsService.hasExportPermission();
      if (!hasPermission) {
        if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('payments.no_export_permission'.tr()),
            backgroundColor: AppTheme.warning,
            duration: const Duration(seconds: 5),
          ),
        );
        }
        return;
      }
    } catch (e) {
            // Continue with export attempt even if permission check fails
    }

    // Show loading indicator
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text('payments.exporting'.tr()),
            ],
          ),
          backgroundColor: AppTheme.info,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    try {
      final result = await _paymentsService.exportPayments(
        search: _searchQuery,
        status: _selectedStatus != 'all' ? _selectedStatus : null,
      );
      
      if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('payments.export_success_with_count'.tr().replaceAll('{total}', '${result['total'] ?? 0}')),
          backgroundColor: AppTheme.success,
          duration: const Duration(seconds: 3),
        ),
      );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Export failed';
        
        if (e.toString().contains('403')) {
          errorMessage = 'Access denied. You do not have permission to export payments. Please contact support.';
        } else if (e.toString().contains('401')) {
          errorMessage = 'Authentication failed. Please log in again.';
        } else if (e.toString().contains('Network')) {
          errorMessage = 'Network error. Please check your internet connection.';
        } else if (e.toString().contains('timeout')) {
          errorMessage = 'Request timeout. Please try again.';
        } else {
          errorMessage = 'Export failed: ${e.toString()}';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Retry',
              textColor: AppTheme.white,
              onPressed: _onExport,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;

    return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: Text('payments.title'.tr()),
          backgroundColor: AppTheme.primary,
          foregroundColor: AppTheme.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _onRefresh,
            ),
          ],
        ),
        body: Column(
          children: [
            // Summary Cards
            if (_payments.isNotEmpty) 
              _buildSummaryCards(isTablet),
            
            // Controls
            _buildControls(isTablet),
            
            // Payments List
            Expanded(
              child: _isLoading && _payments.isEmpty
                  ? const LoadingWidget()
                  : _payments.isEmpty && _errorMessage == null
                      ? EmptyStateWidget(
                          icon: Icons.payment_outlined,
                          title: 'payments.no_payments_found'.tr(),
                          subtitle: 'payments.no_payments_match_filters'.tr(),
                        )
                      : _errorMessage != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                                  const SizedBox(height: 16),
                                  Text(
                                    'payments.error_loading'.tr(),
                                    style: AppTheme.titleLarge.copyWith(
                                      color: AppTheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _errorMessage!,
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: _loadPayments,
                                    child: Text('common.retry'.tr()),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () async => _onRefresh(),
                              child: _buildPaymentsList(),
                            ),
            ),
            
            // Pagination
            if (_totalPages > 1) 
              _buildPaginationControls(),
          ],
        ),
      );
  }

  Widget _buildSummaryCards(bool isTablet) {
    final summary = _paymentsService.calculateSummary(_payments);
    
    return Container(
      padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
      child: isTablet
          ? Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'payments.total_amount'.tr(),
                    '${summary['totalAmount']!.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                    AppTheme.info,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    'Total Commission',
                    '${summary['totalCommission']!.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                    AppTheme.warning,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    'Total Net',
                    '${summary['totalNet']!.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                    AppTheme.success,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Row(
                  children: [
                    Expanded(
                                        child: _buildSummaryCard(
                    'payments.total_amount'.tr(),
                    '${summary['totalAmount']!.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                    AppTheme.info,
                  ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'payments.total_commission'.tr(),
                        '${summary['totalCommission']!.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                        AppTheme.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildSummaryCard(
                  'payments.total_net'.tr(),
                  '${summary['totalNet']!.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
                  AppTheme.success,
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(bool isTablet) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: isTablet
          ? Row(
              children: [
                Expanded(flex: 2, child: _buildSearchField()),
                const SizedBox(width: 16),
                Expanded(flex: 1, child: _buildStatusFilter()),
                const SizedBox(width: 16),
                _buildExportButton(),
                
              ],
            )
          : Column(
              children: [
                _buildSearchField(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(flex: 2, child: _buildStatusFilter()),
                    const SizedBox(width: 8),
                    Expanded(child: _buildExportButton()),
                 
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'payments.search_hint'.tr(),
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

  Widget _buildStatusFilter() {
    return DropdownButtonFormField<String>(
      value: _selectedStatus,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        filled: true,
        fillColor: AppTheme.white,
      ),
      items: [
        DropdownMenuItem(value: 'all', child: Text('payments.all_payments'.tr())),
        DropdownMenuItem(value: 'paid', child: Text('payments.status.paid'.tr())),
        DropdownMenuItem(value: 'pending', child: Text('payments.status.pending'.tr())),
        DropdownMenuItem(value: 'cancelled', child: Text('payments.status.cancelled'.tr())),
        DropdownMenuItem(value: 'failed', child: Text('payments.status.failed'.tr())),
      ],
      onChanged: (value) {
        if (value != null) _onStatusChanged(value);
      },
    );
  }

  Widget _buildExportButton() {
    return ElevatedButton.icon(
      onPressed: _onExport,
      icon: const Icon(Icons.download, size: 16),
      label: Text(
        'payments.export_excel'.tr(),
        style: const TextStyle(fontSize: 11),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.success,
        foregroundColor: AppTheme.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    );
  }

  Widget _buildPaymentsList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _payments.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _payments.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final payment = _payments[index];
        return _buildPaymentCard(payment);
      },
    );
  }

  Widget _buildPaymentCard(PaymentModel payment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Order #${payment.orderId}',
                    style: AppTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(payment.paymentStatus).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    payment.paymentStatus.toUpperCase(),
                    style: AppTheme.labelSmall.copyWith(
                      color: _getStatusColor(payment.paymentStatus),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildPaymentRow(
              'payments.amount'.tr(),
              '${payment.amount.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
            ),
            _buildPaymentRow(
              'Commission Rate',
              '${payment.commissionRate.toStringAsFixed(2)}%',
            ),
            _buildPaymentRow(
              'payments.commission'.tr(),
              '${payment.commissionAmount.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
            ),
            _buildPaymentRow(
              'payments.net_amount'.tr(),
              '${payment.netAmount.toStringAsFixed(2)} ${'products.currency_symbol'.tr()}',
            ),
            if (payment.paymentMethod != null)
              _buildPaymentRow('payments.payment_method'.tr(), payment.paymentMethod!),
            if (payment.paymentDate != null)
              _buildPaymentRow(
                'payments.payment_date'.tr(),
                _formatDate(payment.paymentDate!),
              ),
            if (payment.notes != null)
              _buildPaymentRow('payments.notes'.tr(), payment.notes!),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              value,
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: Border(top: BorderSide(color: AppTheme.grey.withOpacity(0.2))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page info
          Expanded(
            child: Text(
              'Page $_currentPage of $_totalPages (Total: $_total items)',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
          ),

          // Pagination buttons
          Row(
            children: [
              // Previous button
              IconButton(
                onPressed: _currentPage > 1
                    ? () {
                        setState(() {
                          _currentPage--;
                        });
                        _loadPayments();
                      }
                    : null,
                icon: const Icon(Icons.chevron_left),
                color: _currentPage > 1 ? AppTheme.primary : AppTheme.grey,
              ),

              // Page numbers
              ...List.generate(_totalPages > 5 ? 5 : _totalPages, (index) {
                int pageNumber;
                if (_totalPages <= 5) {
                  pageNumber = index + 1;
                } else if (_currentPage <= 3) {
                  pageNumber = index + 1;
                } else if (_currentPage >= _totalPages - 2) {
                  pageNumber = _totalPages - 4 + index;
                } else {
                  pageNumber = _currentPage - 2 + index;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _currentPage = pageNumber;
                      });
                      _loadPayments();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _currentPage == pageNumber
                            ? AppTheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        pageNumber.toString(),
                        style: AppTheme.bodyMedium.copyWith(
                          color: _currentPage == pageNumber
                              ? AppTheme.white
                              : AppTheme.textPrimary,
                          fontWeight: _currentPage == pageNumber
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Next button
              IconButton(
                onPressed: _currentPage < _totalPages
                    ? () {
                        setState(() {
                          _currentPage++;
                        });
                        _loadPayments();
                      }
                    : null,
                icon: const Icon(Icons.chevron_right),
                color: _currentPage < _totalPages
                    ? AppTheme.primary
                    : AppTheme.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppTheme.success;
      case 'pending':
        return AppTheme.warning;
      case 'cancelled':
        return AppTheme.error;
      case 'failed':
        return AppTheme.error;
      default:
        return AppTheme.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
