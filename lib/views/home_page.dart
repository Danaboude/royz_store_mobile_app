// HomePage for ecommerce_mobile
import 'package:ecommerce_mobile/presentation/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../blocs/home_bloc.dart';
import '../models/product.dart';
import 'animations/animated_fade_slide.dart';
import 'search_results_page.dart';
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import 'widgets/custom_bottom_nav_bar.dart';
import 'product_details_page.dart';
import 'customer_profile_page.dart';
import '../services/favorite_service.dart';
import '../blocs/favorite_bloc.dart';
import '../blocs/categories_bloc.dart';
import 'favorite_products_page.dart';
import 'categories_page.dart';
import '../blocs/cart_bloc.dart';
import '../services/auth_service.dart';
import 'cart_page_body.dart';
import 'login_register_page.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/notification_bloc.dart';
import '../presentation/screens/dashboard/dashboard_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  int _currentBanner = 0;
  int _selectedIndex = 0;
  final List<IconData> _navIcons = [
    Icons.home_rounded,
    Icons.category_rounded,
    Icons.shopping_cart_rounded, // Cart icon added
    Icons.favorite_rounded,
    Icons.person_rounded,
  ];
  final TextEditingController searchController = TextEditingController();

  void _onNavBarTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Remove navigation push; show page in body instead
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (!mounted) return;
        if (!_bannerController.hasClients) return;
        final bannerCount = _bannerController.positions.isNotEmpty
            ? _bannerController.positions.first.viewportDimension > 0
                  ? _bannerController.positions.first.maxScrollExtent ~/
                            _bannerController
                                .positions
                                .first
                                .viewportDimension +
                        1
                  : 0
            : 0;
        setState(() {
          _currentBanner = (_bannerController.page?.round() ?? 0) + 1;
          if (_currentBanner >= bannerCount) {
            _currentBanner = 0;
          }
          _bannerController.animateToPage(
            _currentBanner,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        });
      });
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<bool> _checkVendorData() async {
    final prefs = await SharedPreferences.getInstance();
    final vendorUserData = prefs.getString('vendor_user_data');
    return vendorUserData != null && vendorUserData.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 400;
    final bannerHeight = screenHeight * 0.22;
    final categoryAvatarRadius = screenWidth * 0.09;
    final categoryFontSize = isSmallScreen ? 12.0 : 13.0;
    final productCardWidth = screenWidth * 0.42;
    final productImageHeight = screenHeight * 0.16;
    final sectionTitleFontSize = isSmallScreen ? 17.0 : 20.0;

    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>(create: (_) => HomeBloc()..add(HomeLoadEvent())),
        BlocProvider<FavoriteBloc>(
          create: (_) => FavoriteBloc(FavoriteService())..add(LoadFavorites()),
        ),
        BlocProvider<CategoriesBloc>(create: (_) => CategoriesBloc()),
        BlocProvider<ProductsBloc>(create: (_) => ProductsBloc()),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<NotificationBloc>(
          create: (_) => NotificationBloc()..add(LoadUnreadCount()),
        ),
      ],
      child: Scaffold(
        backgroundColor: kWhite,
        appBar: AppBar(
          title: Text('header.home'.tr()),
          backgroundColor: kWhite,
          elevation: 0,
          centerTitle: true,
          leadingWidth: 74,
          leading: Builder(
            builder: (context) {
              final isArabic = context.locale.languageCode == 'ar';
              return TextButton(
                onPressed: () {
                  final newLocale = isArabic
                      ? const Locale('en')
                      : const Locale('ar');
                  context.setLocale(newLocale);
                },
                child: Text(
                  isArabic ? 'English' : 'العربية',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
          actions: [
            // Vendor Dashboard Icon - only shown when vendor data exists
            FutureBuilder<bool>(
              future: _checkVendorData(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data == true) {
                  return IconButton(
                    icon: const Icon(Icons.dashboard),
                    color: appTheme.colorScheme.primary,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DashboardScreen(),
                        ),
                      );
                    },
                    tooltip: 'dashboard.title'.tr(),
                  );
                } else if (snapshot.hasData && snapshot.data == false) {
                  return IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    color: appTheme.colorScheme.primary,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    tooltip: 'Login',
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            // NotificationIconButton(
            //   onTap: () {
            //     Navigator.pushNamed(context, '/notification');
            //   },
            //   iconSize: 24.0,
            //   iconColor: appTheme.colorScheme.primary,
            //   badgeColor: Colors.red,
            //   badgeTextColor: Colors.white,
            // ),
          ],
        ),
        body: _selectedIndex == 1
            ? CategoriesPage()
            : _selectedIndex == 2
            ? CartPageBody() // Show CartPage for cart tab
            : _selectedIndex == 3
            ? FavoriteProductsPage()
            : _selectedIndex == 4
            ? CustomerProfilePage()
            : BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  if (state is HomeLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is HomeLoaded) {
                    return RefreshIndicator(
                      onRefresh: () async =>
                          context.read<HomeBloc>().add(HomeLoadEvent()),
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        children: [
                          // 8. Modern Search Bar
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Material(
                              elevation: 2,
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(30),
                              child: SizedBox(
                                height: 48,
                                child: TextField(
                                  controller: searchController,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (query) {
                                    if (query.trim().isNotEmpty) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SearchResultsPage(
                                            query: query.trim(),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintText: 'homepage.searchPlaceholder'.tr(),
                                    hintStyle: TextStyle(
                                      color: Colors.grey[500],
                                      fontWeight: FontWeight.w400,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      color: Color(0xFF2C2C54),
                                    ),
                                    suffixIcon: searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.clear_rounded,
                                              color: Colors.grey,
                                            ),
                                            splashRadius: 20,
                                            onPressed: () =>
                                                searchController.clear(),
                                          )
                                        : null,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 0,
                                      horizontal: 8,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: BorderSide(
                                        color: Colors.grey[300]!,
                                        width: 1.2,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: BorderSide(
                                        color: Colors.grey[300]!,
                                        width: 1.2,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFF8C291),
                                        width: 2,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    // Add subtle shadow
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 5. Banners carousel with rounded corners, shadow, and page indicators
                          if (state.banners.isNotEmpty)
                            Column(
                              children: [
                                SizedBox(
                                  height: bannerHeight.clamp(120, 240),
                                  child: PageView.builder(
                                    controller: _bannerController,
                                    itemCount: state.banners.length,
                                    itemBuilder: (context, i) =>
                                        AnimatedFadeSlide(
                                          index: i,
                                          direction: Axis.horizontal,
                                          offset: 0.15,
                                          child: Card(
                                            elevation: 8,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 8,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                            ),
                                            shadowColor: kPrimaryColor
                                                .withOpacity(0.07),
                                            clipBehavior: Clip.antiAlias,
                                            child: CachedNetworkImage(
                                              imageUrl:
                                                  state
                                                      .banners[i]['image_url'] ??
                                                  '',
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    state.banners.length,
                                    (index) => AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      width: _currentBanner == index ? 18 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _currentBanner == index
                                            ? kPrimaryColor
                                            : kPrimaryColor.withOpacity(0.2),

                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          topRight: Radius.circular(20),
                                          bottomLeft: Radius.circular(40),
                                          bottomRight: Radius.circular(40),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          // 6. Pill-shaped category chips
                          if (state.categories.isNotEmpty)
                            SizedBox(
                              height: categoryAvatarRadius * 3.4,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                itemCount: state.categories.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(width: screenWidth * 0.03),
                                itemBuilder: (context, i) {
                                  final cat = state.categories[i];
                                  return AnimatedFadeSlide(
                                    index: i,
                                    direction: Axis.vertical,
                                    offset: 0.18,
                                    child: GestureDetector(
                                      onTap: () {
                                        // First, trigger the category-specific API call
                                        context.read<ProductsBloc>().add(
                                          LoadProducts(
                                            categoryId: cat.categoryId,
                                            limit: 16,
                                          ),
                                        );
                                        // Then navigate to categories page
                                        setState(() {
                                          _selectedIndex =
                                              1; // Switch to categories tab
                                        });
                                      },
                                      child: Chip(
                                        backgroundColor: kAccentColor
                                            .withOpacity(0.18),
                                        label: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 2,
                                          ),
                                          child: Text(
                                            context.locale.languageCode == 'ar'
                                                ? cat.nameAr
                                                : cat.nameEn,
                                            style: TextStyle(
                                              fontSize: categoryFontSize,
                                              fontWeight: FontWeight.w600,
                                              color: kPrimaryColor,
                                            ),
                                          ),
                                        ),
                                        elevation: 2,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          // 9. Section divider
                          const SizedBox(height: 18),
                          // 4. Improved typography for section titles
                          _SectionTitle(
                            title: 'homepage.bestSelling'.tr(),
                            fontSize: sectionTitleFontSize + 2,
                          ),
                          _ProductHorizontalList(
                            products: state.bestSellingProducts,
                            cardWidth: productCardWidth,
                            imageHeight: productImageHeight,
                            onShowAllPressed: () {
                              setState(() {
                                _selectedIndex = 1; // Switch to categories tab
                              });
                              // Add a small delay to ensure the page switch happens first
                              Future.delayed(
                                const Duration(milliseconds: 100),
                                () {
                                  // Load all products in CategoriesPage
                                  context.read<ProductsBloc>().add(
                                    LoadProducts(limit: 16),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          _SectionTitle(
                            title: 'homepage.newProducts'.tr(),
                            fontSize: sectionTitleFontSize + 2,
                          ),
                          _ProductHorizontalList(
                            products: state.newProducts,
                            cardWidth: productCardWidth,
                            imageHeight: productImageHeight,
                            onShowAllPressed: () {
                              setState(() {
                                _selectedIndex = 1; // Switch to categories tab
                              });
                              // Add a small delay to ensure the page switch happens first
                              Future.delayed(
                                const Duration(milliseconds: 100),
                                () {
                                  // Load all products in CategoriesPage
                                  context.read<ProductsBloc>().add(
                                    LoadProducts(limit: 16),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                        ],
                      ),
                    );
                  } else if (state is HomeError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox();
                },
              ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _selectedIndex,
          onTap: _onNavBarTap,
          icons: _navIcons,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final double fontSize;
  const _SectionTitle({required this.title, this.fontSize = 20});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        title,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _ProductHorizontalList extends StatelessWidget {
  final List<Product> products;
  final double? cardWidth;
  final double? imageHeight;
  final VoidCallback? onShowAllPressed;
  const _ProductHorizontalList({
    required this.products,
    this.cardWidth,
    this.imageHeight,
    this.onShowAllPressed,
  });
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double effectiveCardWidth = cardWidth ?? screenWidth * 0.42;
    final double effectiveImageHeight = imageHeight ?? screenHeight * 0.16;
    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          'homepage.noProducts'.tr(),
          style: TextStyle(color: kDark.withOpacity(0.5)),
        ),
      );
    }
    return BlocBuilder<FavoriteBloc, FavoriteState>(
      builder: (context, favState) {
        Set<int> favIds = {};
        if (favState is FavoriteLoaded) {
          favIds = favState.favoriteIds.toSet();
        }
        return SizedBox(
          height: effectiveImageHeight + 185,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            itemCount: products.length + 1,
            separatorBuilder: (_, i) => const SizedBox(width: 16),
            itemBuilder: (context, i) {
              if (i < products.length) {
                final p = products[i];
                final isFavorite = favIds.contains(p.productId);
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        transitionDuration: Duration(milliseconds: 400),
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            FadeTransition(
                              opacity: animation,
                              child: ProductDetailsPage(productId: p.productId),
                            ),
                      ),
                    );
                  },
                  child: SizedBox(
                    width: effectiveCardWidth,
                    height: effectiveImageHeight + 170,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Card(
                            elevation: 6,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            color: kWhite,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Stack(
                                  children: [
                                    Hero(
                                      tag: 'product_image_${p.productId}',
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          topRight: Radius.circular(20),
                                          bottomLeft: Radius.circular(40),
                                          bottomRight: Radius.circular(40),
                                        ),
                                        child: CachedNetworkImage(
                                          imageUrl: p.imageUrl,
                                          height: effectiveImageHeight,
                                          width: effectiveCardWidth,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: GestureDetector(
                                        onTap: () async {
                                          final authService = AuthService();
                                          final token = await authService
                                              .getToken();
                                          if (token == null || token.isEmpty) {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    BlocProvider<AuthBloc>(
                                                      create: (_) => AuthBloc(),
                                                      child:
                                                          LoginRegisterPage(),
                                                    ),
                                              ),
                                            );
                                            return;
                                          }
                                          final bloc = context
                                              .read<FavoriteBloc>();
                                          if (isFavorite) {
                                            bloc.add(
                                              RemoveFavorite(p.productId),
                                            );
                                          } else {
                                            bloc.add(AddFavorite(p.productId));
                                          }
                                        },
                                        child: CircleAvatar(
                                          backgroundColor: kPrimaryColor,
                                          radius: 18,
                                          child: Icon(
                                            isFavorite
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            color: kWhite,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          p.name,
                                          maxLines: 3,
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

                                            const Spacer(),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            if (p.originalPrice != null &&
                                                p.originalPrice != p.finalPrice)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: Text(
                                                  '${p.originalPrice?.toStringAsFixed(0)} ${'common.currency'.tr()}',
                                                  style: TextStyle(
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                    color: kDark.withOpacity(
                                                      0.5,
                                                    ),
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            const SizedBox(width: 2),
                                            Icon(
                                              Icons.star_rounded,
                                              color: kSecondaryColor,
                                              size: 14,
                                            ),
                                            Text(
                                              p.averageRating.toStringAsFixed(
                                                1,
                                              ),
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: kPrimaryColor,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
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
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: Icon(
                              p.stock == 0
                                  ? Icons.block
                                  : Icons.shopping_cart_outlined,
                            ),
                            label: Text(
                              p.stock == 0
                                  ? 'common.outOfStock'.tr()
                                  : 'common.addToCart'.tr(),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: p.stock == 0
                                  ? Colors.grey
                                  : kPrimaryColor,
                              foregroundColor: kWhite,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              textStyle: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: p.stock == 0
                                ? null
                                : () async {
                                    final authService = AuthService();
                                    final token = await authService.getToken();
                                    if (token == null || token.isEmpty) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              BlocProvider<AuthBloc>(
                                                create: (_) => AuthBloc(),
                                                child: LoginRegisterPage(),
                                              ),
                                        ),
                                      );
                                      return;
                                    }
                                    final cartBloc = BlocProvider.of<CartBloc>(
                                      context,
                                      listen: false,
                                    );
                                    final completer = Completer<String?>();
                                    cartBloc.add(
                                      AddToCart(
                                        p.productId,
                                        completer: completer,
                                      ),
                                    );
                                    final result = await completer.future;
                                    final isAuthError =
                                        result?.toLowerCase().contains(
                                              'unauthorized',
                                            ) ==
                                            true ||
                                        result?.contains('401') == true;
                                    if (isAuthError) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              BlocProvider<AuthBloc>(
                                                create: (_) => AuthBloc(),
                                                child: LoginRegisterPage(),
                                              ),
                                        ),
                                      );
                                      return;
                                    }
                                    final isSuccess =
                                        (result?.toLowerCase().contains(
                                              'added',
                                            ) ??
                                            false) ||
                                        (result?.toLowerCase().contains(
                                              'itemadded',
                                            ) ??
                                            false);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          (result ?? 'cart.itemAdded').tr(),
                                        ),
                                        backgroundColor: isSuccess
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.secondary
                                            : Theme.of(
                                                context,
                                              ).colorScheme.error,
                                      ),
                                    );
                                  },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                // Show All button at the end
                return AnimatedFadeSlide(
                  index: i,
                  direction: Axis.horizontal,
                  offset: 0.12,
                  child: SizedBox(
                    width: effectiveCardWidth,
                    child: Center(
                      child: OutlinedButton.icon(
                        onPressed: onShowAllPressed,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text('homepage.showAll'.tr()),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }
}
