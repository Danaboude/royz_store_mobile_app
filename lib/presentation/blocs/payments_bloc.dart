// TODO: Run 'flutter pub get' to install dependencies before using this file
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../core/models/payment_model.dart';
import '../services/payments_service.dart';

// Events
abstract class PaymentsEvent extends Equatable {
  const PaymentsEvent();

  @override
  List<Object?> get props => [];
}

class LoadPayments extends PaymentsEvent {
  final int page;
  final String search;
  final String? status;

  const LoadPayments({
    this.page = 1,
    this.search = '',
    this.status,
  });

  @override
  List<Object?> get props => [page, search, status];
}

class LoadMorePayments extends PaymentsEvent {
  const LoadMorePayments();
}

class RefreshPayments extends PaymentsEvent {
  const RefreshPayments();
}

class SearchPayments extends PaymentsEvent {
  final String query;

  const SearchPayments(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterPayments extends PaymentsEvent {
  final String? status;

  const FilterPayments({this.status});

  @override
  List<Object?> get props => [status];
}

// States
abstract class PaymentsState extends Equatable {
  const PaymentsState();

  @override
  List<Object?> get props => [];
}

class PaymentsInitial extends PaymentsState {}

class PaymentsLoading extends PaymentsState {}

class PaymentsLoaded extends PaymentsState {
  final List<PaymentModel> payments;
  final PaymentSummary? summary;
  final int total;
  final int currentPage;
  final int totalPages;
  final bool hasMore;
  final String? searchQuery;
  final String? statusFilter;

  const PaymentsLoaded({
    required this.payments,
    this.summary,
    required this.total,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
    this.searchQuery,
    this.statusFilter,
  });

  @override
  List<Object?> get props => [
    payments,
    summary,
    total,
    currentPage,
    totalPages,
    hasMore,
    searchQuery,
    statusFilter,
  ];

  PaymentsLoaded copyWith({
    List<PaymentModel>? payments,
    PaymentSummary? summary,
    int? total,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? searchQuery,
    String? statusFilter,
  }) {
    return PaymentsLoaded(
      payments: payments ?? this.payments,
      summary: summary ?? this.summary,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }
}

class PaymentsError extends PaymentsState {
  final String message;

  const PaymentsError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class PaymentsBloc extends Bloc<PaymentsEvent, PaymentsState> {
  final PaymentsService _paymentsService;

  PaymentsBloc(this._paymentsService) : super(PaymentsInitial()) {
    on<LoadPayments>(_onLoadPayments);
    on<LoadMorePayments>(_onLoadMorePayments);
    on<RefreshPayments>(_onRefreshPayments);
    on<SearchPayments>(_onSearchPayments);
    on<FilterPayments>(_onFilterPayments);
  }

  Future<void> _onLoadPayments(
    LoadPayments event,
    Emitter<PaymentsState> emit,
  ) async {
    try {
      emit(PaymentsLoading());

      final result = await _paymentsService.getVendorPayments(
        page: event.page,
        limit: 20,
        search: event.search,
        status: event.status,
      );

      if (result['payments'] != null) {
        final paymentsData = result['payments'] as List;
        final total = result['total'] as int;
        final currentPage = result['page'] as int;
        final totalPages = result['totalPages'] as int;
        final hasMore = currentPage < totalPages;

        // Convert JSON data to PaymentModel objects
        final payments = paymentsData.map((paymentData) => 
          PaymentModel.fromJson(paymentData as Map<String, dynamic>)
        ).toList();

                // Calculate summary
        PaymentSummary? summary;
        if (payments.isNotEmpty) {
          summary = PaymentSummary.fromPayments(payments);
        }

        emit(
          PaymentsLoaded(
            payments: payments,
            summary: summary,
            total: total,
            currentPage: currentPage,
            totalPages: totalPages,
            hasMore: hasMore,
            searchQuery: event.search,
            statusFilter: event.status,
          ),
        );
      } else {
        emit(PaymentsError('No payments data found'));
      }
    } catch (e) {
      emit(PaymentsError(e.toString()));
    }
  }

  Future<void> _onLoadMorePayments(
    LoadMorePayments event,
    Emitter<PaymentsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is PaymentsLoaded && currentState.hasMore) {
        final result = await _paymentsService.getVendorPayments(
          page: currentState.currentPage + 1,
          limit: 20,
          search: currentState.searchQuery ?? '',
          status: currentState.statusFilter,
        );

        if (result['payments'] != null) {
          final newPaymentsData = result['payments'] as List;
          final total = result['total'] as int;
          final currentPage = result['page'] as int;
          final totalPages = result['totalPages'] as int;
          final hasMore = currentPage < totalPages;

          // Convert JSON data to PaymentModel objects
          final newPayments = newPaymentsData.map((paymentData) => 
            PaymentModel.fromJson(paymentData as Map<String, dynamic>)
          ).toList();

          // Calculate summary with all payments
          final allPayments = [...currentState.payments, ...newPayments];
          PaymentSummary? summary;
          if (allPayments.isNotEmpty) {
            summary = PaymentSummary.fromPayments(allPayments);
          }

          emit(
            PaymentsLoaded(
              payments: allPayments,
              summary: summary,
              total: total,
              currentPage: currentPage,
              totalPages: totalPages,
              hasMore: hasMore,
              searchQuery: currentState.searchQuery,
              statusFilter: currentState.statusFilter,
            ),
          );
        } else {
          emit(
            PaymentsError('No more payments data found'),
          );
        }
      }
    } catch (e) {
      emit(PaymentsError(e.toString()));
    }
  }

  Future<void> _onRefreshPayments(
    RefreshPayments event,
    Emitter<PaymentsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is PaymentsLoaded) {
        final result = await _paymentsService.getVendorPayments(
          page: 1,
          limit: 20,
          search: currentState.searchQuery ?? '',
          status: currentState.statusFilter,
        );

        if (result['payments'] != null) {
          final paymentsData = result['payments'] as List;
          final total = result['total'] as int;
          final currentPage = result['page'] as int;
          final totalPages = result['totalPages'] as int;
          final hasMore = currentPage < totalPages;

          // Convert JSON data to PaymentModel objects
          final payments = paymentsData.map((paymentData) => 
            PaymentModel.fromJson(paymentData as Map<String, dynamic>)
          ).toList();

          // Calculate summary
          PaymentSummary? summary;
          if (payments.isNotEmpty) {
            summary = PaymentSummary.fromPayments(payments);
          }

          emit(
            PaymentsLoaded(
              payments: payments,
              summary: summary,
              total: total,
              currentPage: currentPage,
              totalPages: totalPages,
              hasMore: hasMore,
              searchQuery: currentState.searchQuery,
              statusFilter: currentState.statusFilter,
            ),
          );
        } else {
          emit(PaymentsError('No payments data found'));
        }
      }
    } catch (e) {
      emit(PaymentsError(e.toString()));
    }
  }

  Future<void> _onSearchPayments(
    SearchPayments event,
    Emitter<PaymentsState> emit,
  ) async {
    try {
      emit(PaymentsLoading());

      final result = await _paymentsService.getVendorPayments(
        page: 1,
        limit: 20,
        search: event.query,
      );

      if (result['payments'] != null) {
        final paymentsData = result['payments'] as List;
        final total = result['total'] as int;
        final currentPage = result['page'] as int;
        final totalPages = result['totalPages'] as int;
        final hasMore = currentPage < totalPages;

        // Convert JSON data to PaymentModel objects
        final payments = paymentsData.map((paymentData) => 
          PaymentModel.fromJson(paymentData as Map<String, dynamic>)
        ).toList();

        // Calculate summary
        PaymentSummary? summary;
        if (payments.isNotEmpty) {
          summary = PaymentSummary.fromPayments(payments);
        }

        emit(
          PaymentsLoaded(
            payments: payments,
            summary: summary,
            total: total,
            currentPage: currentPage,
            totalPages: totalPages,
            hasMore: hasMore,
            searchQuery: event.query,
          ),
        );
      } else {
        emit(PaymentsError('No payments data found'));
      }
    } catch (e) {
      emit(PaymentsError(e.toString()));
    }
  }

  Future<void> _onFilterPayments(
    FilterPayments event,
    Emitter<PaymentsState> emit,
  ) async {
    try {
      emit(PaymentsLoading());

      final currentState = state;
      final searchQuery = currentState is PaymentsLoaded
          ? currentState.searchQuery
          : '';

      final result = await _paymentsService.getVendorPayments(
        page: 1,
        limit: 20,
        search: searchQuery ?? '',
        status: event.status,
      );

      if (result['payments'] != null) {
        final paymentsData = result['payments'] as List;
        final total = result['total'] as int;
        final currentPage = result['page'] as int;
        final totalPages = result['totalPages'] as int;
        final hasMore = currentPage < totalPages;

        // Convert JSON data to PaymentModel objects
        final payments = paymentsData.map((paymentData) => 
          PaymentModel.fromJson(paymentData as Map<String, dynamic>)
        ).toList();

        // Calculate summary
        PaymentSummary? summary;
        if (payments.isNotEmpty) {
          summary = PaymentSummary.fromPayments(payments);
        }

        emit(
          PaymentsLoaded(
            payments: payments,
            summary: summary,
            total: total,
            currentPage: currentPage,
            totalPages: totalPages,
            hasMore: hasMore,
            searchQuery: searchQuery,
            statusFilter: event.status,
          ),
        );
      } else {
        emit(PaymentsError('No payments data found'));
      }
    } catch (e) {
      emit(PaymentsError(e.toString()));
    }
  }
} 