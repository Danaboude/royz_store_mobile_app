import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/favorite_bloc.dart';
import '../models/product.dart';
import 'animations/animated_product_card.dart';
import 'product_details_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../blocs/cart_bloc.dart';
import 'dart:async';

class FavoriteProductsPage extends StatelessWidget {
  const FavoriteProductsPage({super.key});

  void _clearAllFavorites(BuildContext context, List<Product> favorites) {
    final bloc = context.read<FavoriteBloc>();
    for (final p in favorites) {
      bloc.add(RemoveFavorite(p.productId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double cardWidth =
        (screenWidth - 48) / 2; // 16 padding each side + 16 spacing
    final double imageHeight = screenHeight * 0.16;
    return BlocBuilder<FavoriteBloc, FavoriteState>(
      builder: (context, state) {
        if (state is FavoriteLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is FavoriteLoaded) {
          final favorites = state.favoriteProducts;
          if (favorites.isEmpty) {
            return Center(child: Text('favorite.noFavorites'.tr()));
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'favorite.title'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _clearAllFavorites(context, favorites),
                      icon: const Icon(Icons.delete_forever, color: Colors.red),
                      label: Text(
                        'favorite.clearAll'.tr(),
                        style: const TextStyle(color: Colors.red),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.58,
                    ),
                    itemCount: favorites.length,
                    itemBuilder: (context, i) {
                      final p = favorites[i];
                      return AnimatedProductCard(
                        index: i,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: context.read<FavoriteBloc>(),
                                      child: ProductDetailsPage(productId: p.productId),
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                elevation: 6,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                color: kWhite,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(20),
                                            topRight: Radius.circular(20),
                                            bottomLeft: Radius.circular(40),
                                            bottomRight: Radius.circular(40),
                                          ),
                                          child: CachedNetworkImage(
                                            imageUrl: p.imageUrl,
                                            height: imageHeight,
                                            width: cardWidth,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          top: 10,
                                          left: 10,
                                          child: CircleAvatar(
                                            backgroundColor: Colors.white,
                                            radius: 20,
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.favorite,
                                                color: Colors.red,
                                              ),
                                              onPressed: () async {
                                                final authService = AuthService();
                                                final token = await authService.getToken();
                                                if (token == null || token.isEmpty) {
                                                  Navigator.pushNamed(context, '/login');
                                                  return;
                                                }
                                                context.read<FavoriteBloc>().add(RemoveFavorite(p.productId));
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            p.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: kPrimaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                '${p.finalPrice.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: kSecondaryColor,
                                                ),
                                              ),
                                              if (p.originalPrice != null && p.originalPrice != p.finalPrice)
                                                Padding(
                                                  padding: const EdgeInsets.only(left: 8),
                                                  child: Text(
                                                    '${p.originalPrice?.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                                    style: TextStyle(
                                                      decoration: TextDecoration.lineThrough,
                                                      color: kDark.withOpacity(0.5),
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.star_rounded,
                                                color: kSecondaryColor,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                p.averageRating.toStringAsFixed(1),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: kPrimaryColor,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '(${p.reviewCount})',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: kDark.withOpacity(0.5),
                                                ),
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
                            const SizedBox(height: 8),
                            SizedBox(
                              width: cardWidth,
                              child: ElevatedButton.icon(
                                icon: Icon(p.stock == 0 ? Icons.block : Icons.shopping_cart_outlined),
                                label: Text(p.stock == 0 ? 'common.outOfStock'.tr() : 'common.addToCart'.tr()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: p.stock == 0 ? Colors.grey : kPrimaryColor,
                                  foregroundColor: kWhite,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  textStyle: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                onPressed: p.stock == 0
                                    ? null
                                    : () async {
                                        final authService = AuthService();
                                        final token = await authService.getToken();
                                        if (token == null || token.isEmpty) {
                                          Navigator.pushNamed(context, '/login');
                                          return;
                                        }
                                        final cartBloc = BlocProvider.of<CartBloc>(context, listen: false);
                                        final completer = Completer<String?>();
                                        cartBloc.add(AddToCart(p.productId, completer: completer));
                                        final result = await completer.future;
                                        final isSuccess = (result?.toLowerCase().contains('added') ?? false) || (result?.toLowerCase().contains('itemadded') ?? false);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text((result ?? 'cart.itemAdded').tr()),
                                            backgroundColor: isSuccess
                                                ? Theme.of(context).colorScheme.secondary
                                                : Theme.of(context).colorScheme.error,
                                          ),
                                        );
                                      },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        } else if (state is FavoriteError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }
}
