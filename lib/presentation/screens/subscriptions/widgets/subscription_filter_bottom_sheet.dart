import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../models/subscription_model.dart';

class SubscriptionFilterBottomSheet extends StatefulWidget {
  final Function(SubscriptionFilter) onFilterChanged;

  const SubscriptionFilterBottomSheet({
    super.key,
    required this.onFilterChanged,
  });

  @override
  State<SubscriptionFilterBottomSheet> createState() => _SubscriptionFilterBottomSheetState();
}

class _SubscriptionFilterBottomSheetState extends State<SubscriptionFilterBottomSheet> {
  SubscriptionStatus? _selectedStatus;
  SubscriptionType? _selectedType;
  BillingCycle? _selectedBillingCycle;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    
    return Container(
      height: mediaQuery.size.height * 0.7,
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
                  'subscriptions.filter'.tr(),
                  style: AppTheme.headlineSmall,
                ),
                const Spacer(),
                TextButton(
                  onPressed: _clearFilters,
                  child: Text('subscriptions.clear_filters'.tr()),
                ),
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
                  // Status Filter
                  Text(
                    'subscriptions.status'.tr(),
                    style: AppTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: SubscriptionStatus.values.map((status) {
                      final isSelected = _selectedStatus == status;
                      return FilterChip(
                        label: Text(status.name.toUpperCase()),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedStatus = selected ? status : null;
                          });
                        },
                        backgroundColor: AppTheme.background,
                        selectedColor: AppTheme.primary.withOpacity(0.2),
                        checkmarkColor: AppTheme.primary,
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Type Filter
                  Text(
                    'subscriptions.type'.tr(),
                    style: AppTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: SubscriptionType.values.map((type) {
                      final isSelected = _selectedType == type;
                      return FilterChip(
                        label: Text(type.name.toUpperCase()),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = selected ? type : null;
                          });
                        },
                        backgroundColor: AppTheme.background,
                        selectedColor: AppTheme.primary.withOpacity(0.2),
                        checkmarkColor: AppTheme.primary,
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Billing Cycle Filter
                  Text(
                    'subscriptions.billing_cycle'.tr(),
                    style: AppTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: BillingCycle.values.map((cycle) {
                      final isSelected = _selectedBillingCycle == cycle;
                      return FilterChip(
                        label: Text(cycle.name.toUpperCase()),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedBillingCycle = selected ? cycle : null;
                          });
                        },
                        backgroundColor: AppTheme.background,
                        selectedColor: AppTheme.primary.withOpacity(0.2),
                        checkmarkColor: AppTheme.primary,
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Date Range Filter
                  Text(
                    'subscriptions.date_range'.tr(),
                    style: AppTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _selectStartDate(context),
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            _startDate != null 
                                ? '${'subscriptions.start_date'.tr()}: ${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                                : 'subscriptions.start_date'.tr(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _selectEndDate(context),
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            _endDate != null 
                                ? '${'subscriptions.end_date'.tr()}: ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                                : 'subscriptions.end_date'.tr(),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                    child: Text('subscriptions.cancel'.tr()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    child: Text('subscriptions.apply'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedType = null;
      _selectedBillingCycle = null;
      _startDate = null;
      _endDate = null;
    });
  }

  void _selectStartDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
      });
    }
  }

  void _selectEndDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _endDate = date;
      });
    }
  }

  void _applyFilters() {
    final filter = SubscriptionFilter(
      status: _selectedStatus,
      type: _selectedType,
      billingCycle: _selectedBillingCycle,
      startDate: _startDate,
      endDate: _endDate,
    );
    
    widget.onFilterChanged(filter);
    Navigator.pop(context);
  }
} 