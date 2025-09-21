import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/order_model.dart';
import '../services/orders_service.dart';

// Events
abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrders extends OrdersEvent {
  final int page;
  final int limit;
  final String? search;
  final OrderStatus? status;
  final DateTime? startDate;
  final DateTime? endDate;

  const LoadOrders({
    this.page = 1,
    this.limit = 20,
    this.search,
    this.status,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [page, limit, search, status, startDate, endDate];
}

class LoadMoreOrders extends OrdersEvent {
  const LoadMoreOrders();
}

class RefreshOrders extends OrdersEvent {
  const RefreshOrders();
}

class SearchOrders extends OrdersEvent {
  final String query;

  const SearchOrders(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterOrders extends OrdersEvent {
  final OrderFilter filter;

  const FilterOrders(this.filter);

  @override
  List<Object?> get props => [filter];
}

class UpdateOrderStatus extends OrdersEvent {
  final String orderId;
  final OrderStatus status;

  const UpdateOrderStatus(this.orderId, this.status);

  @override
  List<Object?> get props => [orderId, status];
}

// States
abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<Order> orders;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasReachedMax;
  final bool hasMore;
  final String? searchQuery;
  final OrderFilter? currentFilter;

  const OrdersLoaded({
    required this.orders,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    this.hasReachedMax = false,
    this.hasMore = false,
    this.searchQuery,
    this.currentFilter,
  });

  OrdersLoaded copyWith({
    List<Order>? orders,
    int? total,
    int? page,
    int? pageSize,
    int? totalPages,
    bool? hasReachedMax,
    bool? hasMore,
    String? searchQuery,
    OrderFilter? currentFilter,
  }) {
    return OrdersLoaded(
      orders: orders ?? this.orders,
      total: total ?? this.total,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }

  @override
  List<Object?> get props => [
        orders,
        total,
        page,
        pageSize,
        totalPages,
        hasReachedMax,
        hasMore,
        searchQuery,
        currentFilter,
      ];
}

class OrdersError extends OrdersState {
  final String message;

  const OrdersError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersService _ordersService;

  OrdersBloc(this._ordersService) : super(OrdersInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<LoadMoreOrders>(_onLoadMoreOrders);
    on<RefreshOrders>(_onRefreshOrders);
    on<SearchOrders>(_onSearchOrders);
    on<FilterOrders>(_onFilterOrders);
    on<UpdateOrderStatus>(_onUpdateOrderStatus);
  }

  Future<void> _onLoadOrders(LoadOrders event, Emitter<OrdersState> emit) async {
    try {
      emit(OrdersLoading());

      final result = await _ordersService.getVendorOrders(
        page: event.page,
        limit: event.limit,
        search: event.search ?? '',
      );

            // Convert the API response to Order objects
      final ordersData = result['orders'] as List<dynamic>;
            final orders = ordersData.map((orderData) => Order.fromJson(orderData as Map<String, dynamic>)).toList();
            final total = result['total'] as int;
      final page = result['page'] as int;
      final pageSize = result['pageSize'] as int;
      final totalPages = result['totalPages'] as int;

      emit(OrdersLoaded(
        orders: orders,
        total: total,
        page: page,
        pageSize: pageSize,
        totalPages: totalPages,
        hasReachedMax: page >= totalPages,
        hasMore: page < totalPages,
        searchQuery: event.search,
      ));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onLoadMoreOrders(LoadMoreOrders event, Emitter<OrdersState> emit) async {
    final currentState = state;
    if (currentState is OrdersLoaded && !currentState.hasReachedMax) {
      try {
        final nextPage = currentState.page + 1;
        
        final result = await _ordersService.getVendorOrders(
          page: nextPage,
          limit: currentState.pageSize,
          search: currentState.searchQuery ?? '',
        );

        // Convert the API response to Order objects
        final ordersData = result['orders'] as List<dynamic>;
        final newOrders = ordersData.map((orderData) => Order.fromJson(orderData as Map<String, dynamic>)).toList();
        final total = result['total'] as int;
        final page = result['page'] as int;
        final pageSize = result['pageSize'] as int;
        final totalPages = result['totalPages'] as int;

        final allOrders = [...currentState.orders, ...newOrders];

        emit(OrdersLoaded(
          orders: allOrders,
          total: total,
          page: page,
          pageSize: pageSize,
          totalPages: totalPages,
          hasReachedMax: page >= totalPages,
          hasMore: page < totalPages,
          searchQuery: currentState.searchQuery,
          currentFilter: currentState.currentFilter,
        ));
      } catch (e) {
        emit(OrdersError(e.toString()));
      }
    }
  }

  Future<void> _onRefreshOrders(RefreshOrders event, Emitter<OrdersState> emit) async {
    add(const LoadOrders());
  }

  Future<void> _onSearchOrders(SearchOrders event, Emitter<OrdersState> emit) async {
    try {
      emit(OrdersLoading());

      final result = await _ordersService.getVendorOrders(
        page: 1,
        limit: 20,
        search: event.query,
      );

      // Convert the API response to Order objects
      final ordersData = result['orders'] as List<dynamic>;
      final orders = ordersData.map((orderData) => Order.fromJson(orderData as Map<String, dynamic>)).toList();
      final total = result['total'] as int;
      final page = result['page'] as int;
      final pageSize = result['pageSize'] as int;
      final totalPages = result['totalPages'] as int;

      emit(OrdersLoaded(
        orders: orders,
        total: total,
        page: page,
        pageSize: pageSize,
        totalPages: totalPages,
        hasReachedMax: page >= totalPages,
        hasMore: page < totalPages,
        searchQuery: event.query,
      ));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onFilterOrders(FilterOrders event, Emitter<OrdersState> emit) async {
    try {
      emit(OrdersLoading());

      String? status;
      if (event.filter != OrderFilter.all) {
        status = event.filter.name;
      }

      final result = await _ordersService.getVendorOrders(
        page: 1,
        limit: 20,
        search: '',
        status: status,
      );

      // Convert the API response to Order objects
      final ordersData = result['orders'] as List<dynamic>;
      final orders = ordersData.map((orderData) => Order.fromJson(orderData as Map<String, dynamic>)).toList();
      final total = result['total'] as int;
      final page = result['page'] as int;
      final pageSize = result['pageSize'] as int;
      final totalPages = result['totalPages'] as int;

      emit(OrdersLoaded(
        orders: orders,
        total: total,
        page: page,
        pageSize: pageSize,
        totalPages: totalPages,
        hasReachedMax: page >= totalPages,
        hasMore: page < totalPages,
        currentFilter: event.filter,
      ));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onUpdateOrderStatus(UpdateOrderStatus event, Emitter<OrdersState> emit) async {
    try {
      await _ordersService.updateOrderStatus(event.orderId, event.status.name);
      add(const RefreshOrders());
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }
} 