import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../models/subscription_model.dart';
import 'subscription_status_chip.dart';

class SubscriptionDetailsBottomSheet extends StatelessWidget {
  final Subscription subscription;
  final List<SubscriptionPayment> payments;
  final Function(SubscriptionStatus) onStatusUpdate;
  final VoidCallback onCancel;
  final VoidCallback onRenew;
  final Function(Map<String, dynamic>) onCreatePayment;
  final Function(String, PaymentStatus) onUpdatePaymentStatus;

  const SubscriptionDetailsBottomSheet({
    super.key,
    required this.subscription,
    required this.payments,
    required this.onStatusUpdate,
    required this.onCancel,
    required this.onRenew,
    required this.onCreatePayment,
    required this.onUpdatePaymentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Container(
      height: mediaQuery.size.height * 0.9,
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
                  'subscriptions.details'.tr(),
                  style: AppTheme.headlineSmall,
                ),
                const Spacer(),
                SubscriptionStatusChip(status: subscription.status),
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
                  _buildSubscriptionInfo(),
                  const SizedBox(height: 16),
                  _buildCustomerInfo(),
                  const SizedBox(height: 16),
                  _buildItemsList(),
                  const SizedBox(height: 16),
                  _buildPaymentsList(),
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
                    child: Text('subscriptions.close'.tr()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatus(context),
                    child: Text('subscriptions.update_status'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'subscriptions.subscription_info'.tr(),
              style: AppTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'subscriptions.subscription_id'.tr(),
              subscription.id,
            ),
            _buildInfoRow(
              'subscriptions.type'.tr(),
              subscription.type.name.toUpperCase(),
            ),
            _buildInfoRow(
              'subscriptions.billing_cycle'.tr(),
              subscription.billingCycle.name.toUpperCase(),
            ),
            _buildInfoRow(
              'subscriptions.start_date'.tr(),
              DateFormat('MMM dd, yyyy').format(subscription.startDate),
            ),
            _buildInfoRow(
              'subscriptions.end_date'.tr(),
              DateFormat('MMM dd, yyyy').format(subscription.endDate),
            ),
            if (subscription.nextBillingDate != null)
              _buildInfoRow(
                'subscriptions.next_billing'.tr(),
                DateFormat(
                  'MMM dd, yyyy',
                ).format(subscription.nextBillingDate!),
              ),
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
              'subscriptions.customer_info'.tr(),
              style: AppTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'subscriptions.customer_name'.tr(),
              subscription.customerName,
            ),
            _buildInfoRow(
              'subscriptions.customer_email'.tr(),
              subscription.customerEmail,
            ),
            _buildInfoRow(
              'subscriptions.customer_phone'.tr(),
              subscription.customerPhone,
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
            Row(
              children: [
                Text('subscriptions.items'.tr(), style: AppTheme.titleLarge),
                const Spacer(),
                Text(
                  '${subscription.items.length} items',
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...subscription.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            item.description,
                            style: AppTheme.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.unit}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '\$${item.price.toStringAsFixed(2)}',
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

  Widget _buildPaymentsList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('subscriptions.payments'.tr(), style: AppTheme.titleLarge),
                const Spacer(),
                IconButton(
                  onPressed: () => _showCreatePaymentDialog(),
                  icon: const Icon(Icons.add),
                  tooltip: 'subscriptions.add_payment'.tr(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (payments.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'subscriptions.no_payments'.tr(),
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...payments.map((payment) => _buildPaymentItem(payment)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentItem(SubscriptionPayment payment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getPaymentStatusColor(payment.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getPaymentStatusColor(payment.status).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PAY-${payment.id}',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '\$${payment.amount.toStringAsFixed(2)}',
                  style: AppTheme.titleSmall.copyWith(color: AppTheme.success),
                ),
                Text(
                  DateFormat('MMM dd, yyyy').format(payment.dueDate),
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getPaymentStatusColor(payment.status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  payment.status.name.toUpperCase(),
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (payment.paymentMethod != null)
                Text(payment.paymentMethod!, style: AppTheme.bodySmall),
            ],
          ),
        ],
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
            Text('subscriptions.total'.tr(), style: AppTheme.titleLarge),
            const SizedBox(height: 8),
            _buildInfoRow(
              'subscriptions.monthly_price'.tr(),
              '\$${subscription.monthlyPrice.toStringAsFixed(2)}',
            ),
            _buildInfoRow(
              'subscriptions.total_price'.tr(),
              '\$${subscription.totalPrice.toStringAsFixed(2)}',
            ),
            if (subscription.notes != null &&
                subscription.notes!.isNotEmpty) ...[
              const Divider(),
              Text('subscriptions.notes'.tr(), style: AppTheme.titleMedium),
              const SizedBox(height: 4),
              Text(subscription.notes!, style: AppTheme.bodyMedium),
            ],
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
          Expanded(child: Text(label, style: AppTheme.bodyMedium)),
          Text(
            value,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return AppTheme.success;
      case PaymentStatus.pending:
        return AppTheme.warning;
      case PaymentStatus.failed:
        return AppTheme.error;
      case PaymentStatus.refunded:
        return AppTheme.info;
      case PaymentStatus.cancelled:
        return AppTheme.grey;
    }
  }

  void _updateStatus(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('subscriptions.update_status'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: SubscriptionStatus.values
              .map(
                (status) => ListTile(
                  title: Text(status.name.toUpperCase()),
                  onTap: () {
                    Navigator.pop(context);
                    onStatusUpdate(status);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  void _showCreatePaymentDialog() {
    // This would show a dialog to create a new payment
    // For now, we'll create a simple payment
    final paymentData = {
      'amount': subscription.monthlyPrice,
      'dueDate': DateTime.now().add(const Duration(days: 30)),
      'paymentMethod': 'Credit Card',
    };
    onCreatePayment(paymentData);
  }
}
