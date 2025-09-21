import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../models/order_model.dart';

class OrderFilterBottomSheet extends StatefulWidget {
  final Function(OrderFilter) onFilterChanged;

  const OrderFilterBottomSheet({
    super.key,
    required this.onFilterChanged,
  });

  @override
  State<OrderFilterBottomSheet> createState() => _OrderFilterBottomSheetState();
}

class _OrderFilterBottomSheetState extends State<OrderFilterBottomSheet> {
  OrderFilter _selectedFilter = OrderFilter.all;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Title
          Text(
            'orders.filter'.tr(),
            style: AppTheme.headlineSmall,
          ),
          
          const SizedBox(height: 16),
          
          // Filter options
          ...OrderFilter.values.map((filter) => ListTile(
            title: Text(filter.name.tr()),
            leading: Radio<OrderFilter>(
              value: filter,
              groupValue: _selectedFilter,
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
              },
            ),
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
            },
          )),
          
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('common.cancel'.tr()),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onFilterChanged(_selectedFilter);
                    Navigator.pop(context);
                  },
                  child: Text('orders.apply'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 