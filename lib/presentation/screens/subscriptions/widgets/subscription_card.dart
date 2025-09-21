import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../models/subscription_model.dart';
import 'subscription_status_chip.dart';

class SubscriptionCard extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback onTap;
  final Function(SubscriptionStatus) onStatusUpdate;
  final VoidCallback onCancel;
  final VoidCallback onRenew;

  const SubscriptionCard({
    super.key,
    required this.subscription,
    required this.onTap,
    required this.onStatusUpdate,
    required this.onCancel,
    required this.onRenew,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTablet = mediaQuery.size.width > 600;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 20 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with ID and Status
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subscription.id,
                          style: AppTheme.titleMedium.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subscription.customerName,
                          style: AppTheme.bodyLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SubscriptionStatusChip(status: subscription.status),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Subscription Type and Billing Cycle
              Row(
                children: [
                  _buildInfoChip(
                    subscription.type.name.toUpperCase(),
                    _getTypeColor(subscription.type),
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    subscription.billingCycle.name.toUpperCase(),
                    AppTheme.info,
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Price Information
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'subscriptions.monthly_price'.tr(),
                          style: AppTheme.bodySmall,
                        ),
                        Text(
                          '\$${subscription.monthlyPrice.toStringAsFixed(2)}',
                          style: AppTheme.titleMedium.copyWith(
                            color: AppTheme.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'subscriptions.total_price'.tr(),
                          style: AppTheme.bodySmall,
                        ),
                        Text(
                          '\$${subscription.totalPrice.toStringAsFixed(2)}',
                          style: AppTheme.titleMedium.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Date Information
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'subscriptions.start_date'.tr(),
                          style: AppTheme.bodySmall,
                        ),
                        Text(
                          DateFormat('MMM dd, yyyy').format(subscription.startDate),
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'subscriptions.end_date'.tr(),
                          style: AppTheme.bodySmall,
                        ),
                        Text(
                          DateFormat('MMM dd, yyyy').format(subscription.endDate),
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              if (subscription.nextBillingDate != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${'subscriptions.next_billing'.tr()}: ${DateFormat('MMM dd, yyyy').format(subscription.nextBillingDate!)}',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: const BorderSide(color: AppTheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: Text(
                        'subscriptions.cancel'.tr(),
                        style: AppTheme.labelSmall,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onRenew,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        foregroundColor: AppTheme.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: Text(
                        'subscriptions.renew'.tr(),
                        style: AppTheme.labelSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: AppTheme.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getTypeColor(SubscriptionType type) {
    switch (type) {
      case SubscriptionType.basic:
        return AppTheme.info;
      case SubscriptionType.premium:
        return AppTheme.warning;
      case SubscriptionType.enterprise:
        return AppTheme.primary;
      case SubscriptionType.custom:
        return AppTheme.success;
    }
  }
} 