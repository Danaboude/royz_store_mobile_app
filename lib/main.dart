import 'package:ecommerce_mobile/core/services/auth_service.dart' as vendorauth;
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'views/home_page.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'blocs/cart_bloc.dart';
import 'blocs/favorite_bloc.dart';
import 'blocs/notification_bloc.dart';
import 'services/favorite_service.dart';
import 'views/splash_screen.dart';
import 'views/login_register_page.dart';
import 'views/notification_page.dart';
import 'views/promotions_page.dart';
import 'views/placeholder_pages.dart';
import 'views/user_type_selection_screen.dart';
// Core imports
import 'core/services/api_service.dart' as vendor;
import 'core/blocs/language/language_bloc.dart';
import 'core/blocs/auth/auth_bloc.dart';
// Presentation imports
import 'presentation/blocs/dashboard_bloc.dart';
import 'presentation/blocs/products_bloc.dart';
import 'presentation/blocs/orders_bloc.dart';
import 'presentation/blocs/subscriptions_bloc.dart';
import 'presentation/blocs/payments_bloc.dart';
import 'presentation/services/dashboard_service.dart';
import 'presentation/services/products_service.dart';
import 'presentation/services/orders_service.dart';
import 'presentation/services/subscriptions_service.dart';
import 'presentation/services/payments_service.dart';
import 'presentation/screens/landing/landing_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize notification service
  await NotificationService().initialize();

  // Initialize API service
  await vendor.ApiService().initialize();

  // Ensure token is loaded and set on Dio before app starts
  final authService = AuthService();
  await authService.getToken();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      startLocale:  const Locale('ar'),
      fallbackLocale: const Locale('ar'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Original providers
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<FavoriteBloc>(
          create: (_) => FavoriteBloc(FavoriteService())..add(LoadFavorites()),
        ),
        BlocProvider<NotificationBloc>(create: (_) => NotificationBloc()),
        // Core providers
        BlocProvider(create: (context) => LanguageBloc()),
        BlocProvider(
          create: (context) => AuthBloc(authService: vendorauth.AuthService()),
        ),
        // Presentation providers
        BlocProvider(create: (context) => DashboardBloc(DashboardService())),
        BlocProvider(create: (context) => ProductsBloc(ProductsService())),
        BlocProvider(create: (context) => OrdersBloc(OrdersService())),
        BlocProvider(
          create: (context) => SubscriptionsBloc(SubscriptionsService()),
        ),
        BlocProvider(create: (context) => PaymentsBloc(PaymentsService())),
      ],
      child: MaterialApp(
        title: 'Royz Store',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        navigatorKey: NotificationService
            .navigatorKey, // Add this for notification navigation
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        home: const SplashScreen(),
        routes: {
          // Original routes
          '/home': (context) => HomePage(),
          '/login': (context) => LoginRegisterPage(),
          '/notifications': (context) => NotificationPage(),
          '/promotions': (context) => PromotionsPage(), // Add promotions route
          '/order-details': (context) => OrderDetailsPage(),
          '/delivery-tracking': (context) => DeliveryTrackingPage(),
          '/product-details': (context) => ProductDetailsPage(),
          '/product-reviews': (context) => ProductReviewsPage(),
          '/category': (context) => CategoryPage(),
          '/user-type-selection': (context) => const UserTypeSelectionScreen(),
          // Presentation routes
          '/landing': (context) => const LandingScreen(),
          '/vendor-login': (context) => const LoginScreen(),
          '/vendor-dashboard': (context) => const DashboardScreen(),
        },
      ),
    );
  }
}
