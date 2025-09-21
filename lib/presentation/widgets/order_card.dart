import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../models/order_model.dart';
import 'order_status_chip.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;
  final Function(OrderStatus)? onStatusUpdate;
  final bool? isSelected;
  final ValueChanged<bool?>? onSelectionChanged;

  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onStatusUpdate,
    this.isSelected,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final isTablet = screenWidth > 600;

    return Card(
      elevation: 2,
      margin: EdgeInsets.all(screenWidth * 0.02),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected == true 
            ? BorderSide(color: AppTheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with order ID, status, and selection
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Selection checkbox
                  if (onSelectionChanged != null)
                    Checkbox(
                      value: isSelected ?? false,
                      onChanged: onSelectionChanged,
                      activeColor: AppTheme.primary,
                    ),
                  
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          'orders.order_number'.tr().replaceAll('{id}', order.id),
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(child: OrderStatusChip(status: order.status)),
                ],
              ),

              const SizedBox(height: 8),

              // Customer info
              _buildInfoRow(
                'orders.customer_name'.tr(),
                order.customerName,
                icon: Icons.person,
              ),

              _buildInfoRow(
                'orders.customer_phone'.tr(),
                order.customerPhone,
                icon: Icons.phone,
              ),

              // Order details
              const SizedBox(height: 4),
              _buildInfoRow(
                'orders.items_count'.tr(),
                'orders.items_count_text'.tr().replaceAll('{count}', order.items.length.toString()),
                icon: Icons.shopping_bag,
              ),

              _buildInfoRow(
                'orders.total_amount'.tr(),
                'orders.total_amount_text'.tr().replaceAll('{amount}', order.total.toStringAsFixed(2)),
                icon: Icons.attach_money,
                isTotal: true,
              ),

              // Payment method
              _buildInfoRow(
                'orders.payment_method'.tr(),
                order.paymentMethod,
                icon: Icons.payment,
              ),

              // Order date
              _buildInfoRow(
                'orders.order_date'.tr(),
                'orders.order_date_format'.tr()
                    .replaceAll('{month}', order.createdAt.month.toString())
                    .replaceAll('{day}', order.createdAt.day.toString())
                    .replaceAll('{year}', order.createdAt.year.toString()),
                icon: Icons.calendar_today,
              ),

              // Delivery address
              if (order.deliveryAddress.isNotEmpty)
                _buildInfoRow(
                  'orders.delivery_address'.tr(),
                  order.deliveryAddress,
                  icon: Icons.location_on,
                ),

              // Action buttons - only show for pending orders
              if (onStatusUpdate != null &&
                  order.status == OrderStatus.pending) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showStatusUpdateDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          foregroundColor: AppTheme.white,
                        ),
                        child: Text('orders.start_processing'.tr()),
                      ),
                    ),
                  ],
                ),
              ],

              // Additional actions for other statuses
              if (order.status != OrderStatus.pending) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onTap,
                        child: Text('orders.view_details'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    IconData? icon,
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppTheme.textSecondary),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              label,
              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: AppTheme.bodySmall.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppTheme.primary : AppTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showStatusUpdateDialog(BuildContext context) {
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
            onPressed: () {
              Navigator.pop(context);
              onStatusUpdate?.call(OrderStatus.processing);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: AppTheme.white,
            ),
            child: Text('orders.start_processing'.tr()),
          ),
        ],
      ),
    );
  }
}
