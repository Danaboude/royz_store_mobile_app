import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../blocs/categories_bloc.dart';
import '../blocs/favorite_bloc.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../blocs/cart_bloc.dart';
import 'dart:async';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final ScrollController _scrollController = ScrollController();
  int? _selectedCategoryId;
  bool _isInitialized = false;
  bool _hasLoadedInitialProducts = false;
  bool _isLoadingMore = false;
  Timer? _scrollDebounceTimer;

  void _loadInitialProducts() {
    if (!_hasLoadedInitialProducts) {
      final productsBloc = context.read<ProductsBloc>();
      if (!productsBloc.isClosed) {
        productsBloc.add(LoadProducts(limit: 16));
      }
      _hasLoadedInitialProducts = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoriesBloc>().add(LoadCategories());
      // Load initial products after a short delay to ensure proper initialization
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          final productsBloc = context.read<ProductsBloc>();
          if (!productsBloc.isClosed) {
          _loadInitialProducts();
          }
        }
      });
      _isInitialized = true;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Removed automatic product loading to prevent conflicts
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollDebounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    // Cancel any existing timer
    _scrollDebounceTimer?.cancel();
    
    // Debounce the scroll event to prevent multiple rapid calls
    _scrollDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final state = context.read<ProductsBloc>().state;

        // Only load more if we're not already loading and there's more data
        if (state is ProductsLoaded && 
            state.hasMore && 
            !_isLoadingMore) {
          _isLoadingMore = true;
          context.read<ProductsBloc>().add(
            LoadMoreProducts(
              categoryId: _selectedCategoryId,
              orderBy: null,
              limit: 16,
            ),
          );
        }
      }
    });
  }

  void _onCategorySelected(int? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });

    if (categoryId != null) {
      context.read<ProductsBloc>().add(
        LoadProducts(categoryId: categoryId, limit: 16),
      );
    } else {
      context.read<ProductsBloc>().add(LoadProducts(limit: 16));
    }
  }

  void _selectCategoryFromHome(int categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });
    context.read<ProductsBloc>().add(
      LoadProducts(categoryId: categoryId, limit: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ensure products are loaded when page is first accessed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isInitialized && !_hasLoadedInitialProducts) {
        _loadInitialProducts();
      }
    });

    return BlocListener<ProductsBloc, ProductsState>(
      listener: (context, state) {
        if (state is ProductsLoading && _isInitialized) {
          // Reset loading flag when starting a new load
          _isLoadingMore = false;
        } else if (state is ProductsLoaded && _isInitialized) {
          // Reset loading flag when loading is complete
          _isLoadingMore = false;
          
          // Only update category selection if this is a new category load, not when loading more
          if (state.products.isNotEmpty && !_isLoadingMore) {
            final firstProduct = state.products.first;
            final productCategoryId = firstProduct.categoryId;

            // Only auto-select category if we explicitly loaded a specific category
            // Don't auto-select when loading all products
            if (_selectedCategoryId == null) {
              // Check if this is a category-specific load (fewer products, all same category)
              final allSameCategory = state.products.every(
                (product) => product.categoryId == productCategoryId,
              );
              if (allSameCategory && state.products.length < 16) {
                setState(() {
                  _selectedCategoryId = productCategoryId;
                });
              } else {}
            }
          } else {}
        } else if (state is ProductsLoadingMore && _isInitialized) {
          // Keep the loading flag true when loading more
          _isLoadingMore = true;
        } else if (state is ProductsError && _isInitialized) {
          // Reset loading flag on error
          _isLoadingMore = false;
        }
      },
      child: Column(
        children: [
          // Top filter row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: BlocBuilder<CategoriesBloc, CategoriesState>(
              builder: (context, categoriesState) {
                                if (categoriesState is CategoriesLoading) {
                  return const SizedBox(
                    height: 48,
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (categoriesState is CategoriesError) {
                  return SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        'Error: ${categoriesState.message}',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                } else if (categoriesState is CategoriesLoaded) {
                  print(
                    '[DEBUG] Categories loaded: ${categoriesState.categories.length} categories',
                  );
                  print(
                    '[DEBUG] Categories data: ${categoriesState.categories}',
                  );

                  return SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categoriesState.categories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('categories.allProducts'.tr()),
                              selected: _selectedCategoryId == null,
                              onSelected: (_) => _onCategorySelected(null),
                            ),
                          );
                        }
                        final category = categoriesState.categories[index - 1];
                        print(
                          '[DEBUG] Building category at index $index: $category',
                        );

                        final categoryId = category['category_id'];
                        if (categoryId == null) {
                          print(
                            '[DEBUG] Category ID is null for category: $category',
                          );
                          return const SizedBox.shrink();
                        }

                        // Get current locale to determine which name to show
                        final currentLocale = context.locale.languageCode;
                        final categoryName = currentLocale == 'ar'
                            ? (category['name_ar'] as String? ??
                                  category['name_en'] as String? ??
                                  'Unknown')
                            : (category['name_en'] as String? ??
                                  category['name_ar'] as String? ??
                                  'Unknown');
                        print(
                          '[DEBUG] Category: id=$categoryId, name=$categoryName, locale=$currentLocale',
                        );

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(categoryName),
                            selected: _selectedCategoryId == categoryId,
                            onSelected: (_) => _onCategorySelected(categoryId),
                          ),
                        );
                      },
                    ),
                  );
                }

                // Default loading state
                return const SizedBox(
                  height: 48,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
          ),
          // Products grid
          Expanded(
            child: BlocBuilder<ProductsBloc, ProductsState>(
              builder: (context, productsState) {
                                if (productsState is ProductsLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading products...'),
                      ],
                    ),
                  );
                } else if (productsState is ProductsError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${productsState.message}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<ProductsBloc>().add(
                              LoadProducts(limit: 16),
                            );
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                } else if (productsState is ProductsLoaded || productsState is ProductsLoadingMore) {
                  // Use the same products list for both states to maintain scroll position
                  final products = productsState is ProductsLoaded 
                      ? productsState.products 
                      : (productsState as ProductsLoadingMore).products;
                  final hasMore = productsState is ProductsLoaded 
                      ? productsState.hasMore 
                      : (productsState as ProductsLoadingMore).hasMore;
                  
                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text('categories.noProducts'.tr()),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<ProductsBloc>().add(
                        RefreshProducts(limit: 16),
                      );
                    },
                    child: Stack(
                      children: [
                        GridView.builder(
                          key: const ValueKey('products_grid'),
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.58,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                          controller: _scrollController,
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return _ProductCard(product: product);
                          },
                        ),
                        // Loading indicator overlay when loading more products
                        if (productsState is ProductsLoadingMore)
                          Positioned.fill(
                            child: Container(
                              color: Colors.black.withOpacity(0.1),
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(height: 16),
                                    Text(
                                      'Loading more products...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }

                // Default state - show loading
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading products...'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double effectiveCardWidth = screenWidth * 0.44;
    final double effectiveImageHeight = screenHeight * 0.16;
    // Debug print for product data

    return BlocBuilder<FavoriteBloc, FavoriteState>(
      builder: (context, favState) {
        Set<int> favIds = {};
        if (favState is FavoriteLoaded) {
          favIds = favState.favoriteIds.toSet();
        }
        final isFavorite = favIds.contains(product.productId);

        return SizedBox(
          width: effectiveCardWidth,
          height: effectiveImageHeight ,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: Card(
                  elevation: 6,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  color: Colors.white,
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
                              imageUrl: product.imageUrl,
                              height: effectiveImageHeight,
                              width: effectiveCardWidth,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            left: 10,
                            child: GestureDetector(
                              onTap: () async {
                                final authService = AuthService();
                                final token = await authService.getToken();
                                if (token == null || token.isEmpty) {
                                  Navigator.pushNamed(context, '/login');
                                  return;
                                }
                                final bloc = context.read<FavoriteBloc>();
                                if (isFavorite) {
                                  bloc.add(RemoveFavorite(product.productId));
                                } else {
                                  bloc.add(AddFavorite(product.productId));
                                }
                              },
                              child: CircleAvatar(
                                backgroundColor: kPrimaryColor,
                                radius: 18,
                                child: Icon(
                                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  color: kWhite,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kPrimaryColor),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${product.finalPrice.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: kSecondaryColor),
                                    ),
                                    if (product.originalPrice != null && product.originalPrice! > 0 && product.originalPrice != product.finalPrice)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          '${product.originalPrice?.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                          style: TextStyle(
                                            decoration: TextDecoration.lineThrough,
                                            color: kDark.withOpacity(0.5),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const Spacer(),
                                Icon(Icons.star_rounded, color: kSecondaryColor, size: 18),
                                const SizedBox(width: 2),
                                Text(product.averageRating.toStringAsFixed(1), style: TextStyle(fontSize: 14, color: kPrimaryColor)),
                                const SizedBox(width: 4),
                                Text('(${product.reviewCount})', style: TextStyle(fontSize: 12, color: kDark.withOpacity(0.5))),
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
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(product.stock == 0 ? Icons.block : Icons.shopping_cart_outlined),
                    label: Text(product.stock == 0 ? 'common.outOfStock'.tr() : 'common.addToCart'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: product.stock == 0 ? Colors.grey : kPrimaryColor,
                      foregroundColor: kWhite,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      textStyle: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: product.stock == 0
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
                            cartBloc.add(AddToCart(product.productId, completer: completer));
                            final result = await completer.future;
                            final isAuthError = result?.toLowerCase().contains('unauthorized') == true || result?.contains('401') == true;
                            if (isAuthError) {
                              Navigator.pushNamed(context, '/login');
                              return;
                            }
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
              ),
            ],
          ),
        );
      },
    );
  }
}
