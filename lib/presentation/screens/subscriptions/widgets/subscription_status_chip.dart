import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../models/subscription_model.dart';

class SubscriptionStatusChip extends StatelessWidget {
  final SubscriptionStatus status;

  const SubscriptionStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(status),
            size: 12,
            color: _getStatusColor(status),
          ),
          const SizedBox(width: 4),
          Text(
            status.name.toUpperCase(),
            style: AppTheme.labelSmall.copyWith(
              color: _getStatusColor(status),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(SubscriptionStatus status) {
    switch (status) {
      case SubscriptionStatus.active:
        return AppTheme.success;
      case SubscriptionStatus.inactive:
        return AppTheme.grey;
      case SubscriptionStatus.pending:
        return AppTheme.warning;
      case SubscriptionStatus.cancelled:
        return AppTheme.error;
      case SubscriptionStatus.expired:
        return AppTheme.error;
      case SubscriptionStatus.suspended:
        return AppTheme.warning;
    }
  }

  IconData _getStatusIcon(SubscriptionStatus status) {
    switch (status) {
      case SubscriptionStatus.active:
        return Icons.check_circle;
      case SubscriptionStatus.inactive:
        return Icons.circle_outlined;
      case SubscriptionStatus.pending:
        return Icons.schedule;
      case SubscriptionStatus.cancelled:
        return Icons.cancel;
      case SubscriptionStatus.expired:
        return Icons.timer_off;
      case SubscriptionStatus.suspended:
        return Icons.pause_circle;
    }
  }
} 