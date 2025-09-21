import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../blocs/cart_bloc.dart';
import 'package:flutter/scheduler.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'checkout_page.dart';

class CartPageBody extends StatefulWidget {
  const CartPageBody({super.key});

  @override
  State<CartPageBody> createState() => _CartPageBodyState();
}

class _CartPageBodyState extends State<CartPageBody> {
  int? _loadingItemId;
  bool _checkoutPressed = false;
  bool _showSpinner = false;

  @override
  void initState() {
    super.initState();
    // Always fetch cart when this page is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartBloc>().add(LoadCart());
    });
  }

  void _onCheckoutPressed() async {
    setState(() {
      _checkoutPressed = true;
      _showSpinner = false;
    });
    await Future.delayed(const Duration(milliseconds: 120));
    setState(() {
      _checkoutPressed = false;
      _showSpinner = true;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() => _showSpinner = false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<CartBloc>(),
          child: CheckoutPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartLoading && _loadingItemId != null) {
          // Do nothing, keep showing loading indicator for item
        } else if (state is CartLoaded && _loadingItemId != null) {
          setState(() {
            _loadingItemId = null;
          });
        } else if (state is CartError && _loadingItemId != null) {
          setState(() {
            _loadingItemId = null;
          });
        }
      },
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state is CartLoading && _loadingItemId == null) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is CartError) {
            if (state.message == 'cart.unauthorized'.tr()) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('cart.unauthorized'.tr(), style: TextStyle(fontSize: 16)),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: Text('common.login'.tr()),
                    ),
                  ],
                ),
              );
            }
            return Center(child: Text(state.message));
          }
          if (state is CartLoaded) {
            final items = state.items;
            final total = state.total;
            if (items.isEmpty) {
              return Center(child: Text('cart.empty'.tr()));
            }
            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Opacity(
                        opacity: _loadingItemId == item.id ? 0.5 : 1.0,
                        child: Stack(
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.07),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: item.imageUrl.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: item.imageUrl,
                                              width: 72,
                                              height: 72,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Container(
                                                width: 72,
                                                height: 72,
                                                color: Colors.grey[200],
                                                child: Icon(Icons.image, size: 40, color: Colors.grey[400]),
                                              ),
                                              errorWidget: (context, url, error) => Container(
                                                width: 72,
                                                height: 72,
                                                color: Colors.grey[200],
                                                child: Icon(Icons.broken_image, size: 40, color: Colors.grey[400]),
                                              ),
                                            )
                                          : Container(
                                              width: 72,
                                              height: 72,
                                              color: Colors.grey[200],
                                              child: Icon(Icons.image, size: 40, color: Colors.grey[400]),
                                            ),
                                    ),
                                    SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.primary),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Text(
                                                '${item.price.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                                key: ValueKey(item.price),
                                                style: TextStyle(
                                                  color: Theme.of(context).colorScheme.secondary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              if (item.originalPrice != null && item.originalPrice != item.price)
                                                Padding(
                                                  padding: const EdgeInsets.only(left: 8.0),
                                                  child: Text(
                                                    '${item.originalPrice?.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                                    style: TextStyle(
                                                      decoration: TextDecoration.lineThrough,
                                                      color: Colors.grey,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              if (item.discountPercentage != null && item.discountPercentage! > 0)
                                                Padding(
                                                  padding: const EdgeInsets.only(left: 6.0),
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: Colors.redAccent.withOpacity(0.13),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      '-${item.discountPercentage?.toStringAsFixed(0)}%',
                                                      style: TextStyle(
                                                        color: Colors.redAccent,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    IconButton(
                                                      icon: Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                                                      splashRadius: 20,
                                                      onPressed: item.quantity > 1 && _loadingItemId == null
                                                          ? () {
                                                              setState(() {
                                                                _loadingItemId = item.id;
                                                              });
                                                              context.read<CartBloc>().add(UpdateQuantity(item.id, item.quantity - 1));
                                                            }
                                                          : null,
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                      child: AnimatedSwitcher(
                                                        duration: Duration(milliseconds: 300),
                                                        child: Text(
                                                          '${item.quantity}',
                                                          key: ValueKey(item.quantity),
                                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                        ),
                                                      ),
                                                    ),
                                                    IconButton(
                                                      icon: Icon(Icons.add_circle_outline, color: Colors.green),
                                                      splashRadius: 20,
                                                      onPressed: (item.quantity >= item.stock || _loadingItemId != null)
                                                          ? () {
                                                              if (item.quantity >= item.stock) {
                                                                SchedulerBinding.instance.addPostFrameCallback((_) {
                                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                                    SnackBar(
                                                                      content: Text('cart.maxStockReached'.tr()),
                                                                      backgroundColor: Colors.orange,
                                                                    ),
                                                                  );
                                                                });
                                                              }
                                                            }
                                                          : () {
                                                              setState(() {
                                                                _loadingItemId = item.id;
                                                              });
                                                              context.read<CartBloc>().add(UpdateQuantity(item.id, item.quantity + 1));
                                                            },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Spacer(),
                                              IconButton(
                                                icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                                                onPressed: _loadingItemId == null
                                                    ? () {
                                                        setState(() {
                                                          _loadingItemId = item.id;
                                                        });
                                                        context.read<CartBloc>().add(RemoveItem(item.id));
                                                      }
                                                    : null,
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
                            if (_loadingItemId == item.id)
                              Positioned.fill(
                                child: Container(
                                  color: Colors.white.withOpacity(0.5),
                                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('cart.total'.tr(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          AnimatedSwitcher(
                            duration: Duration(milliseconds: 400),
                            child: Text(
                              '${total.toStringAsFixed(0)} ${'common.currency'.tr()}',
                              key: ValueKey(total),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SizedBox(
                              width: constraints.maxWidth,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedScale(
                                    scale: _checkoutPressed ? 0.93 : 1.0,
                                    duration: const Duration(milliseconds: 120),
                                    curve: Curves.easeInOut,
                                    child: AnimatedOpacity(
                                      opacity: _showSpinner ? 0.0 : 1.0,
                                      duration: const Duration(milliseconds: 180),
                                      child: ElevatedButton.icon(
                                        icon: Icon(Icons.payment_rounded, size: 24),
                                        label: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                                          child: Text('cart.checkout'.tr(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: Size(constraints.maxWidth, 0),
                                          backgroundColor: Theme.of(context).colorScheme.secondary,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(vertical: 18),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          elevation: 3,
                                        ),
                                        onPressed: _onCheckoutPressed,
                                      ),
                                    ),
                                  ),
                                  if (_showSpinner)
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 32,
                                            height: 32,
                                            child: CircularProgressIndicator(strokeWidth: 3),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return SizedBox();
        },
      ),
    );
  }
} 