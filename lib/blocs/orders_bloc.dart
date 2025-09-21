import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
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

  const LoadOrders({
    this.page = 1,
    this.limit = 20,
    this.search,
  });

  @override
  List<Object?> get props => [page, limit, search];
}

class LoadOrderDetails extends OrdersEvent {
  final String orderId;

  const LoadOrderDetails(this.orderId);

  @override
  List<Object> get props => [orderId];
}

class LoadOrderDeliveryInfo extends OrdersEvent {
  final String orderId;

  const LoadOrderDeliveryInfo(this.orderId);

  @override
  List<Object> get props => [orderId];
}

class CancelOrder extends OrdersEvent {
  final String orderId;

  const CancelOrder(this.orderId);

  @override
  List<Object> get props => [orderId];
}

class RefreshOrders extends OrdersEvent {}

// States
abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<Map<String, dynamic>> orders;
  final int total;
  final int page;
  final int totalPages;
  final bool hasReachedMax;

  const OrdersLoaded({
    required this.orders,
    required this.total,
    required this.page,
    required this.totalPages,
    this.hasReachedMax = false,
  });

  OrdersLoaded copyWith({
    List<Map<String, dynamic>>? orders,
    int? total,
    int? page,
    int? totalPages,
    bool? hasReachedMax,
  }) {
    return OrdersLoaded(
      orders: orders ?? this.orders,
      total: total ?? this.total,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [orders, total, page, totalPages, hasReachedMax];
}

class OrderDetailsLoaded extends OrdersState {
  final Map<String, dynamic> order;

  const OrderDetailsLoaded(this.order);

  @override
  List<Object> get props => [order];
}

class OrderDeliveryInfoLoaded extends OrdersState {
  final Map<String, dynamic> deliveryInfo;

  const OrderDeliveryInfoLoaded(this.deliveryInfo);

  @override
  List<Object> get props => [deliveryInfo];
}

class OrdersError extends OrdersState {
  final String message;

  const OrdersError(this.message);

  @override
  List<Object> get props => [message];
}

class OrderCancelled extends OrdersState {
  final String orderId;

  const OrderCancelled(this.orderId);

  @override
  List<Object> get props => [orderId];
}

// Bloc
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc() : super(OrdersInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<LoadOrderDetails>(_onLoadOrderDetails);
    on<LoadOrderDeliveryInfo>(_onLoadOrderDeliveryInfo);
    on<CancelOrder>(_onCancelOrder);
    on<RefreshOrders>(_onRefreshOrders);
  }

  Future<void> _onLoadOrders(
    LoadOrders event,
    Emitter<OrdersState> emit,
  ) async {
    try {
      emit(OrdersLoading());

      final response = await OrdersService.getOrders(
        page: event.page,
        limit: event.limit,
        search: event.search,
      );

      final orders = List<Map<String, dynamic>>.from(response['data'] ?? []);
      final total = response['total'] ?? 0;
      final page = response['page'] ?? 1;
      final totalPages = response['totalPages'] ?? 1;

      emit(OrdersLoaded(
        orders: orders,
        total: total,
        page: page,
        totalPages: totalPages,
        hasReachedMax: page >= totalPages,
      ));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onLoadOrderDetails(
    LoadOrderDetails event,
    Emitter<OrdersState> emit,
  ) async {
    try {
      emit(OrdersLoading());

      final response = await OrdersService.getOrderById(event.orderId);
      final order = response['data'] ?? response;

      emit(OrderDetailsLoaded(order));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onLoadOrderDeliveryInfo(
    LoadOrderDeliveryInfo event,
    Emitter<OrdersState> emit,
  ) async {
    try {
      emit(OrdersLoading());

      final response = await OrdersService.getOrderDeliveryInfo(event.orderId);
      final deliveryInfo = response['data'] ?? response;

      emit(OrderDeliveryInfoLoaded(deliveryInfo));
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onCancelOrder(
    CancelOrder event,
    Emitter<OrdersState> emit,
  ) async {
    try {
      final response = await OrdersService.cancelOrder(event.orderId);
      if (response['success'] != false) {
        emit(OrderCancelled(event.orderId));
      } else {
        emit(OrdersError(response['error'] ?? 'Failed to cancel order'));
      }
    } catch (e) {
      emit(OrdersError(e.toString()));
    }
  }

  Future<void> _onRefreshOrders(
    RefreshOrders event,
    Emitter<OrdersState> emit,
  ) async {
    add(const LoadOrders(page: 1, limit: 20));
  }
} 