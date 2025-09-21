import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

// Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboard extends DashboardEvent {
  const LoadDashboard();
}

class RefreshDashboard extends DashboardEvent {
  const RefreshDashboard();
}

class LoadVendorAnalytics extends DashboardEvent {
  final int? vendorId;

  const LoadVendorAnalytics({this.vendorId});

  @override
  List<Object?> get props => [vendorId];
}

class LoadDashboardStatistics extends DashboardEvent {
  const LoadDashboardStatistics();
}

class LoadRecentOrders extends DashboardEvent {
  final int limit;

  const LoadRecentOrders({this.limit = 5});

  @override
  List<Object?> get props => [limit];
}

class LoadTopProducts extends DashboardEvent {
  final int limit;

  const LoadTopProducts({this.limit = 5});

  @override
  List<Object?> get props => [limit];
}

// States
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final VendorAnalytics? analytics;
  final Map<String, dynamic>? statistics;
  final List<dynamic>? recentOrders;
  final List<dynamic>? topProducts;
  final bool hasAnalytics;
  final bool hasStatistics;
  final bool hasRecentOrders;
  final bool hasTopProducts;

  const DashboardLoaded({
    this.analytics,
    this.statistics,
    this.recentOrders,
    this.topProducts,
    this.hasAnalytics = false,
    this.hasStatistics = false,
    this.hasRecentOrders = false,
    this.hasTopProducts = false,
  });

  @override
  List<Object?> get props => [
        analytics,
        statistics,
        recentOrders,
        topProducts,
        hasAnalytics,
        hasStatistics,
        hasRecentOrders,
        hasTopProducts,
      ];

  DashboardLoaded copyWith({
    VendorAnalytics? analytics,
    Map<String, dynamic>? statistics,
    List<dynamic>? recentOrders,
    List<dynamic>? topProducts,
    bool? hasAnalytics,
    bool? hasStatistics,
    bool? hasRecentOrders,
    bool? hasTopProducts,
  }) {
    return DashboardLoaded(
      analytics: analytics ?? this.analytics,
      statistics: statistics ?? this.statistics,
      recentOrders: recentOrders ?? this.recentOrders,
      topProducts: topProducts ?? this.topProducts,
      hasAnalytics: hasAnalytics ?? this.hasAnalytics,
      hasStatistics: hasStatistics ?? this.hasStatistics,
      hasRecentOrders: hasRecentOrders ?? this.hasRecentOrders,
      hasTopProducts: hasTopProducts ?? this.hasTopProducts,
    );
  }
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardService _dashboardService;

  DashboardBloc(this._dashboardService) : super(DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<RefreshDashboard>(_onRefreshDashboard);
    on<LoadVendorAnalytics>(_onLoadVendorAnalytics);
    on<LoadDashboardStatistics>(_onLoadDashboardStatistics);
    on<LoadRecentOrders>(_onLoadRecentOrders);
    on<LoadTopProducts>(_onLoadTopProducts);
  }

  Future<void> _onLoadDashboard(LoadDashboard event, Emitter<DashboardState> emit) async {
        try {
            emit(DashboardLoading());

      // Load vendor analytics first (this contains most of the dashboard data)
            final analyticsResult = await _dashboardService.getVendorAnalytics();
            if (analyticsResult['success'] == true && analyticsResult['analytics'] != null) {
                                        try {
          final analytics = analyticsResult['analytics'] as VendorAnalytics;
          
          // Load additional data in parallel
                    final futures = await Future.wait([
            _dashboardService.getRecentOrders(),
            _dashboardService.getTopProducts(),
          ]);

          final recentOrdersResult = futures[0];
          final topProductsResult = futures[1];
          
                                        emit(DashboardLoaded(
            analytics: analytics,
            statistics: {
              'totalOrders': analytics.vendor.totalOrders,
              'totalRevenue': analytics.vendor.totalRevenue,
              'totalProducts': analytics.vendor.totalProducts,
              'monthlyRevenue': analytics.vendor.totalRevenue,
              'pendingOrders': 0,
              'completedOrders': 0,
            },
            recentOrders: recentOrdersResult['success'] ? recentOrdersResult['orders'] : null,
            topProducts: topProductsResult['success'] ? topProductsResult['products'] : null,
            hasAnalytics: true,
            hasStatistics: true,
            hasRecentOrders: recentOrdersResult['success'],
            hasTopProducts: topProductsResult['success'],
          ));
        } catch (e) {
                    // If analytics casting fails, try to load basic data
          final futures = await Future.wait([
            _dashboardService.getRecentOrders(),
            _dashboardService.getTopProducts(),
          ]);

          final recentOrdersResult = futures[0] ;
          final topProductsResult = futures[1];
          
                    emit(DashboardLoaded(
            analytics: null,
            statistics: {
              'totalOrders': 0,
              'totalRevenue': 0.0,
              'totalProducts': 0,
              'monthlyRevenue': 0.0,
              'pendingOrders': 0,
              'completedOrders': 0,
            },
            recentOrders: recentOrdersResult['success'] ? recentOrdersResult['orders'] : null,
            topProducts: topProductsResult['success'] ? topProductsResult['products'] : null,
            hasAnalytics: false,
            hasStatistics: true,
            hasRecentOrders: recentOrdersResult['success'],
            hasTopProducts: topProductsResult['success'],
          ));
        }
      } else {
                // If analytics fails, try to load basic data
        final futures = await Future.wait([
        _dashboardService.getRecentOrders(),
          _dashboardService.getTopProducts(),
        ]);

        final recentOrdersResult = futures[0] ;
        final topProductsResult = futures[1];
        
                emit(DashboardLoaded(
          analytics: null,
          statistics: {
            'totalOrders': 0,
            'totalRevenue': 0.0,
            'totalProducts': 0,
            'monthlyRevenue': 0.0,
            'pendingOrders': 0,
            'completedOrders': 0,
          },
          recentOrders: recentOrdersResult['success'] ? recentOrdersResult['orders'] : null,
          topProducts: topProductsResult['success'] ? topProductsResult['products'] : null,
          hasAnalytics: false,
          hasStatistics: true,
          hasRecentOrders: recentOrdersResult['success'],
          hasTopProducts: topProductsResult['success'],
        ));
      }
    } catch (e) {
            emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onRefreshDashboard(RefreshDashboard event, Emitter<DashboardState> emit) async {
    try {
      final currentState = state;
      if (currentState is DashboardLoaded) {
        // Refresh vendor analytics first
        final analyticsResult = await _dashboardService.getVendorAnalytics();
        
        if (analyticsResult['success'] == true && analyticsResult['analytics'] != null) {
          final analytics = analyticsResult['analytics'] as VendorAnalytics;
          
          // Refresh additional data in parallel
          final futures = await Future.wait([
            _dashboardService.getRecentOrders(),
            _dashboardService.getTopProducts(),
          ]);

          final recentOrdersResult = futures[0] ;
          final topProductsResult = futures[1] ;

          emit(DashboardLoaded(
            analytics: analytics,
            statistics: {
              'totalOrders': analytics.vendor.totalOrders,
              'totalRevenue': analytics.vendor.totalRevenue,
              'totalProducts': analytics.vendor.totalProducts,
              'monthlyRevenue': analytics.vendor.totalRevenue,
              'pendingOrders': 0,
              'completedOrders': 0,
            },
            recentOrders: recentOrdersResult['success'] ? recentOrdersResult['orders'] : currentState.recentOrders,
            topProducts: topProductsResult['success'] ? topProductsResult['products'] : currentState.topProducts,
            hasAnalytics: true,
            hasStatistics: true,
            hasRecentOrders: recentOrdersResult['success'],
            hasTopProducts: topProductsResult['success'],
          ));
        } else {
          // If analytics fails, keep current analytics but refresh other data
          final futures = await Future.wait([
            _dashboardService.getRecentOrders(),
            _dashboardService.getTopProducts(),
          ]);

          final recentOrdersResult = futures[0];
          final topProductsResult = futures[1] ;

          emit(DashboardLoaded(
            analytics: currentState.analytics,
            statistics: currentState.statistics,
            recentOrders: recentOrdersResult['success'] ? recentOrdersResult['orders'] : currentState.recentOrders,
            topProducts: topProductsResult['success'] ? topProductsResult['products'] : currentState.topProducts,
            hasAnalytics: currentState.hasAnalytics,
            hasStatistics: currentState.hasStatistics,
            hasRecentOrders: recentOrdersResult['success'],
            hasTopProducts: topProductsResult['success'],
          ));
        }
      }
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onLoadVendorAnalytics(LoadVendorAnalytics event, Emitter<DashboardState> emit) async {
    try {
      final result = event.vendorId != null
          ? await _dashboardService.getVendorAnalyticsById(event.vendorId!)
          : await _dashboardService.getVendorAnalytics();

      if (result['success'] == true) {
        final currentState = state;
        if (currentState is DashboardLoaded) {
          emit(currentState.copyWith(
            analytics: result['analytics'],
            hasAnalytics: true,
          ));
        } else {
          emit(DashboardLoaded(
            analytics: result['analytics'],
            hasAnalytics: true,
          ));
        }
      } else {
        emit(DashboardError(result['error'] ?? 'Failed to load analytics'));
      }
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onLoadDashboardStatistics(LoadDashboardStatistics event, Emitter<DashboardState> emit) async {
    try {
      final result = await _dashboardService.getVendorAnalytics();

      if (result['success'] == true) {
        final currentState = state;
        if (currentState is DashboardLoaded) {
          emit(currentState.copyWith(
            statistics: result['statistics'],
            hasStatistics: true,
          ));
        } else {
          emit(DashboardLoaded(
            statistics: result['statistics'],
            hasStatistics: true,
          ));
        }
      } else {
        emit(DashboardError(result['error'] ?? 'Failed to load statistics'));
      }
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onLoadRecentOrders(LoadRecentOrders event, Emitter<DashboardState> emit) async {
    try {
      final result = await _dashboardService.getRecentOrders(limit: event.limit);

      if (result['success'] == true) {
        final currentState = state;
        if (currentState is DashboardLoaded) {
          emit(currentState.copyWith(
            recentOrders: result['orders'],
            hasRecentOrders: true,
          ));
        } else {
          emit(DashboardLoaded(
            recentOrders: result['orders'],
            hasRecentOrders: true,
          ));
        }
      } else {
        emit(DashboardError(result['error'] ?? 'Failed to load recent orders'));
      }
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onLoadTopProducts(LoadTopProducts event, Emitter<DashboardState> emit) async {
    try {
      final result = await _dashboardService.getTopProducts(limit: event.limit);

      if (result['success'] == true) {
        final currentState = state;
        if (currentState is DashboardLoaded) {
          emit(currentState.copyWith(
            topProducts: result['products'],
            hasTopProducts: true,
          ));
        } else {
          emit(DashboardLoaded(
            topProducts: result['products'],
            hasTopProducts: true,
          ));
        }
      } else {
        emit(DashboardError(result['error'] ?? 'Failed to load top products'));
      }
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
} 