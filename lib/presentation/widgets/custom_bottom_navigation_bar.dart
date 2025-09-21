import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';

class CustomBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<CustomBottomNavigationBar> createState() => _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  @override
  Widget build(BuildContext context) {
    double displayWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = displayWidth < 400;
    
    return Container(
      margin: EdgeInsets.all(displayWidth * .05),
      height: displayWidth * .155,
      decoration: BoxDecoration(
        color: AppTheme.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
        borderRadius: BorderRadius.circular(50),
      ),
      child: ListView.builder(
        itemCount: 5, // Dashboard, Products, Orders, Payments, Subscriptions
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: displayWidth * .01),
        itemBuilder: (context, index) => InkWell(
          onTap: () {
            widget.onTap(index);
            HapticFeedback.lightImpact();
          },
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(seconds: 1),
                curve: Curves.fastLinearToSlowEaseIn,
                width: index == widget.currentIndex
                    ? (isSmallScreen ? displayWidth * .28 : displayWidth * .32)
                    : (isSmallScreen ? displayWidth * .16 : displayWidth * .18),
                alignment: Alignment.center,
                child: AnimatedContainer(
                  duration: const Duration(seconds: 1),
                  curve: Curves.fastLinearToSlowEaseIn,
                  height: index == widget.currentIndex ? displayWidth * .12 : 0,
                  width: index == widget.currentIndex ? displayWidth * .32 : 0,
                  decoration: BoxDecoration(
                    color: index == widget.currentIndex
                        ? AppTheme.primary.withOpacity(.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(seconds: 1),
                curve: Curves.fastLinearToSlowEaseIn,
                width: index == widget.currentIndex
                    ? (isSmallScreen ? displayWidth * .27 : displayWidth * .31)
                    : (isSmallScreen ? displayWidth * .16 : displayWidth * .18),
                alignment: Alignment.center,
                child: Stack(
                  children: [
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(seconds: 1),
                          curve: Curves.fastLinearToSlowEaseIn,
                          width: index == widget.currentIndex ? (isSmallScreen ? displayWidth * .11 : displayWidth * .13) : 0,
                        ),
                        AnimatedOpacity(
                          opacity: index == widget.currentIndex ? 1 : 0,
                          duration: const Duration(seconds: 1),
                          curve: Curves.fastLinearToSlowEaseIn,
                          child: Text(
                            index == widget.currentIndex
                                ? _getLabel(index)
                                : '',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 9,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(seconds: 1),
                          curve: Curves.fastLinearToSlowEaseIn,
                          width: index == widget.currentIndex ? (isSmallScreen ? displayWidth * .02 : displayWidth * .03) : (isSmallScreen ? 16 : 20),
                        ),
                        Icon(
                          _getIcon(index),
                          size: displayWidth * .070,
                          color: index == widget.currentIndex
                              ? AppTheme.primary
                              : AppTheme.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIcon(int index) {
    switch (index) {
      case 0:
        return Icons.dashboard_rounded;
      case 1:
        return Icons.inventory_rounded;
      case 2:
        return Icons.shopping_cart_rounded;
      case 3:
        return Icons.payment_rounded;
      case 4:
        return Icons.subscriptions_rounded;
      default:
        return Icons.dashboard_rounded;
    }
  }

  String _getLabel(int index) {
    switch (index) {
      case 0:
        return 'dashboard.title'.tr();
      case 1:
        return 'products.title'.tr();
      case 2:
        return 'orders.title'.tr();
      case 3:
        return 'payments.title'.tr();
      case 4:
        return 'subscriptions.title'.tr();
      default:
        return 'dashboard.title'.tr();
    }
  }
} 