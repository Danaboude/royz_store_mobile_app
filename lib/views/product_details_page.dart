import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/product_details_bloc.dart';
import '../services/product_details_service.dart';
import '../theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/product_media.dart';
import 'widgets/product_media_carousel.dart';
import 'widgets/product_reviews_view.dart';
import '../blocs/favorite_bloc.dart';
import '../blocs/cart_bloc.dart';
import '../services/auth_service.dart';
import 'dart:async';
import '../blocs/auth_bloc.dart';
import 'login_register_page.dart';

class ProductDetailsPage extends StatefulWidget {
  final int productId;
  const ProductDetailsPage({super.key, required this.productId});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int _tabIndex = 0; // 0: Description, 1: Reviews

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 400;
    final carouselHeight = screenHeight * 0.28;
    final sectionPadding = EdgeInsets.all(isSmallScreen ? 10 : 20);
    final cardPadding = EdgeInsets.all(isSmallScreen ? 10 : 18);
    final titleFontSize = isSmallScreen ? 18.0 : 22.0;
    final priceFontSize = isSmallScreen ? 16.0 : 20.0;
    final discountFontSize = isSmallScreen ? 12.0 : 15.0;
    final tabFontSize = isSmallScreen ? 14.0 : 16.0;
    final tabPadding = EdgeInsets.symmetric(vertical: isSmallScreen ? 10 : 14);
    final buttonPadding = EdgeInsets.symmetric(vertical: isSmallScreen ? 10 : 16);
    final buttonFontSize = isSmallScreen ? 14.0 : 16.0;
    return BlocProvider<CartBloc>(
      create: (_) => CartBloc(),
      child: BlocProvider(
        create: (_) => ProductDetailsBloc(service: ProductDetailsService())
          ..add(LoadProductDetails(widget.productId))
          ..add(LoadProductMedia(widget.productId)),
        child: BlocBuilder<ProductDetailsBloc, ProductDetailsFullState>(
          builder: (context, state) {
            if (state.loadingProduct) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            } else if (state.errorProduct != null) {
              return Scaffold(
                appBar: AppBar(),
                body: Center(child: Text(state.errorProduct!)),
              );
            } else if (state.product != null) {
              final product = state.product!;
              return Scaffold(
                appBar: AppBar(
                  title: Text('product.details'.tr(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: titleFontSize)),
                  backgroundColor: kWhite,
                  foregroundColor: kPrimaryColor,
                  elevation: 0,
                ),
                body: ListView(
                  padding: sectionPadding,
                  children: [
                    // Media carousel or main image
                    if (state.loadingMedia)
                      SizedBox(
                        height: carouselHeight,
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    else if (state.mediaList != null && state.mediaList!.isNotEmpty)
                      ProductMediaCarousel(
                        mediaList: [
                          if (product.imageUrl.isNotEmpty)
                            ProductMedia(url: product.imageUrl, type: 'image'),
                          ...state.mediaList!.where((m) => m.url != product.imageUrl),
                        ],
                        width: double.infinity,
                        height: carouselHeight,
                      )
                    else if (state.errorMedia != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: product.imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              height: carouselHeight,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                height: carouselHeight,
                                color: kAccentColor.withOpacity(0.12),
                                child: Center(
                                  child: Image.asset('assets/images/royz.png', width: 80, height: 80, fit: BoxFit.contain),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                height: carouselHeight,
                              color: kAccentColor.withOpacity(0.12),
                              child: Center(
                                child: Image.asset('assets/images/royz.png', width: 80, height: 80, fit: BoxFit.contain),
                              ),
                            ),
                          )
                        : Container(
                              height: carouselHeight,
                            color: kAccentColor.withOpacity(0.12),
                            child: Center(
                              child: Image.asset('assets/images/royz.png', width: 80, height: 80, fit: BoxFit.contain),
                            ),
                          ),
                    )
                  else
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: product.imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              height: carouselHeight,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                height: carouselHeight,
                                color: kAccentColor.withOpacity(0.12),
                                child: Center(
                                  child: Image.asset('assets/images/royz.png', width: 80, height: 80, fit: BoxFit.contain),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                height: carouselHeight,
                              color: kAccentColor.withOpacity(0.12),
                              child: Center(
                                child: Image.asset('assets/images/royz.png', width: 80, height: 80, fit: BoxFit.contain),
                              ),
                            ),
                          )
                        : Container(
                              height: carouselHeight,
                            color: kAccentColor.withOpacity(0.12),
                            child: Center(
                              child: Image.asset('assets/images/royz.png', width: 80, height: 80, fit: BoxFit.contain),
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
                  // Product name
                  Text(product.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: titleFontSize, color: kPrimaryColor)),
                  const SizedBox(height: 10),
                  // Price and discount
                  Row(
                    children: [
                      Text(
                        '${product.finalPrice.toStringAsFixed(0)} ${'common.currency'.tr()}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: priceFontSize, color: kSecondaryColor),
                      ),
                      if (product.hasActiveDiscount && product.originalPrice != null && product.originalPrice != product.finalPrice)
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Text(
                            '${product.originalPrice?.toStringAsFixed(0)} ${'common.currency'.tr()}',
                            style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: kDark.withOpacity(0.5),
                              fontSize: discountFontSize,
                            ),
                          ),
                        ),
                      if (product.discountPercentage != null)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: kSecondaryColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '-${product.discountPercentage!.toStringAsFixed(0)}%',
                            style: TextStyle(color: kWhite, fontSize: discountFontSize, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Rating and reviews
                  Row(
                    children: [
                      Icon(Icons.star_rounded, color: kSecondaryColor, size: isSmallScreen ? 16 : 20),
                      const SizedBox(width: 4),
                      Text(product.averageRating.toStringAsFixed(1), style: TextStyle(fontSize: isSmallScreen ? 13 : 16, color: kPrimaryColor)),
                      const SizedBox(width: 8),
                      Text('(${product.reviewCount})', style: TextStyle(fontSize: isSmallScreen ? 11 : 14, color: kDark.withOpacity(0.5))),
                    ],
                  ),
                  SizedBox(height: isSmallScreen ? 18 : 30),
                  // Add to cart and favorite (simple row)
                  Row(
                    children: [
                      Expanded(
                        child: product.stock == 0
                            ? ElevatedButton.icon(
                                onPressed: null,
                                icon: const Icon(Icons.remove_shopping_cart_rounded),
                                label: Text('common.outOfStock'.tr()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[400],
                                  foregroundColor: Colors.white,
                                  padding: buttonPadding,
                                  textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: buttonFontSize),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              )
                            : ElevatedButton.icon(
                                onPressed: () async {
                                  final authService = AuthService();
                                  final token = await authService.getToken();
                                  if (token == null || token.isEmpty) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => BlocProvider<AuthBloc>(
                                          create: (_) => AuthBloc(),
                                          child: LoginRegisterPage(),
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  // Show quantity dialog
                                  int quantity = 1;
                                  final result = await showDialog<int>(
                                    context: context,
                                    builder: (context) {
                                      int tempQty = 1;
                                      return StatefulBuilder(
                                        builder: (context, setState) {
                                          return AlertDialog(
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: Row(
                                              children: [
                                                Icon(Icons.shopping_cart_rounded, color: Theme.of(context).colorScheme.secondary, size: 28),
                                                SizedBox(width: 10),
                                                Text('cart.setQuantity'.tr(), style: TextStyle(fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text('cart.selectQuantity'.tr(), style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                                                SizedBox(height: 18),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    IconButton(
                                                      icon: Icon(Icons.remove_circle, color: tempQty > 1 ? Colors.redAccent : Colors.grey, size: 32),
                                                      onPressed: tempQty > 1 ? () => setState(() => tempQty--) : null,
                                                    ),
                                                    Container(
                                                      margin: const EdgeInsets.symmetric(horizontal: 16),
                                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                      decoration: BoxDecoration(
                                                        color: Theme.of(context).colorScheme.secondary.withOpacity(0.08),
                                                        borderRadius: BorderRadius.circular(12),
                                                        border: Border.all(color: Theme.of(context).colorScheme.secondary, width: 1.2),
                                                      ),
                                                      child: Text('$tempQty', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary)),
                                                    ),
                                                    IconButton(
                                                      icon: Icon(Icons.add_circle, color: tempQty < product.stock ? Colors.green : Colors.grey, size: 32),
                                                      onPressed: tempQty < product.stock ? () => setState(() => tempQty++) : null,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text('/ ${product.stock}', style: TextStyle(fontSize: 15, color: Colors.grey[600])),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.grey[700],
                                                  textStyle: TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                child: Text('common.cancel'.tr()),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  if (tempQty > product.stock) {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: Text('cart.maxStockReached'.tr()),
                                                        backgroundColor: Colors.orange,
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  Navigator.pop(context, tempQty);
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Theme.of(context).colorScheme.secondary,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                                  textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                ),
                                                child: Text('common.ok'.tr()),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  );
                                  if (result == null) return;
                                  quantity = result;
                                  final cartBloc = BlocProvider.of<CartBloc>(context, listen: false);
                                  final completer = Completer<String?>();
                                  cartBloc.add(AddToCart(product.productId, completer: completer, quantity: quantity));
                                  final addResult = await completer.future;
                                  final isAuthError = addResult?.toLowerCase().contains('unauthorized') == true || addResult?.contains('401') == true;
                                  if (isAuthError) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => BlocProvider<AuthBloc>(
                                          create: (_) => AuthBloc(),
                                          child: LoginRegisterPage(),
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  final isSuccess = (addResult?.toLowerCase().contains('added') ?? false) || (addResult?.toLowerCase().contains('itemadded') ?? false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text((addResult ?? 'cart.itemAdded').tr()),
                                      backgroundColor: isSuccess
                                          ? Theme.of(context).colorScheme.secondary
                                          : Theme.of(context).colorScheme.error,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.shopping_cart_rounded),
                                label: Text('common.addToCart'.tr()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  foregroundColor: kWhite,
                                  padding: buttonPadding,
                                  textStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: buttonFontSize),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                      ),
                      SizedBox(width: isSmallScreen ? 8 : 16),
                      BlocBuilder<FavoriteBloc, FavoriteState>(
                        builder: (context, favState) {
                          final productId = product.productId;
                          bool isFavorite = false;
                          if (favState is FavoriteLoaded) {
                            isFavorite = favState.favoriteIds.contains(productId);
                          }
                          return Container(
                            decoration: BoxDecoration(
                              color: kAccentColor.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: IconButton(
                              icon: Icon(
                                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: kSecondaryColor,
                              ),
                              onPressed: () async {
                                final authService = AuthService();
                                final token = await authService.getToken();
                                if (token == null || token.isEmpty) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider<AuthBloc>(
                                        create: (_) => AuthBloc(),
                                        child: LoginRegisterPage(),
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                final bloc = context.read<FavoriteBloc>();
                                if (isFavorite) {
                                  bloc.add(RemoveFavorite(productId));
                                } else {
                                  bloc.add(AddFavorite(productId));
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: isSmallScreen ? 18 : 30),
                  // Tabs for Description/Reviews
                  Container(
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: kDark.withOpacity(0.04), blurRadius: 8)],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tabIndex = 0),
                            child: Container(
                              padding: tabPadding,
                              decoration: BoxDecoration(
                                color: _tabIndex == 0 ? kAccentColor.withOpacity(0.12) : Colors.transparent,
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
                              ),
                              alignment: Alignment.center,
                              child: Text('product.description'.tr(), style: TextStyle(fontWeight: FontWeight.bold, color: _tabIndex == 0 ? kPrimaryColor : kDark.withOpacity(0.5), fontSize: tabFontSize)),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tabIndex = 1),
                            child: Container(
                              padding: tabPadding,
                              decoration: BoxDecoration(
                                color: _tabIndex == 1 ? kAccentColor.withOpacity(0.12) : Colors.transparent,
                                borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12)),
                              ),
                              alignment: Alignment.center,
                              child: Text('Reviews'.tr(), style: TextStyle(fontWeight: FontWeight.bold, color: _tabIndex == 1 ? kPrimaryColor : kDark.withOpacity(0.5), fontSize: tabFontSize)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 6 : 10),
                  if (_tabIndex == 0)
                    // Description Tab
                  if (product.description.isNotEmpty)
                    Card(
                      color: kWhite,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: EdgeInsets.zero,
                      child: Padding(
                          padding: cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                              Text('product.description'.tr(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmallScreen ? 14 : 16, color: kPrimaryColor)),
                            Html(
                              data: product.description,
                              style: {
                                "body": Style(
                                    fontSize: FontSize(isSmallScreen ? 12 : 15),
                                  color: kDark.withOpacity(0.85),
                                  textAlign: TextAlign.right,
                                ),
                                "hr": Style(height: Height(0), margin: Margins.zero,padding: HtmlPaddings(top: HtmlPadding(0))),
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_tabIndex == 1)
                    // Reviews Tab
                    ProductReviewsView(productId: product.productId),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    ));
  }
} 