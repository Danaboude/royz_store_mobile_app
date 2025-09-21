import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/payment_model.dart';
import '../../services/payment_service.dart';

// Events
abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class LoadPayments extends PaymentEvent {
  final int page;
  final int limit;
  final String? search;
  final String? status;

  const LoadPayments({
    this.page = 1,
    this.limit = 10,
    this.search,
    this.status,
  });

  @override
  List<Object?> get props => [page, limit, search, status];
}

class LoadPaymentDetails extends PaymentEvent {
  final int paymentId;

  const LoadPaymentDetails(this.paymentId);

  @override
  List<Object> get props => [paymentId];
}

class ExportPayments extends PaymentEvent {
  final String? search;
  final String? status;
  final String format;

  const ExportPayments({
    this.search,
    this.status,
    this.format = 'excel',
  });

  @override
  List<Object?> get props => [search, status, format];
}

class LoadPaymentStatistics extends PaymentEvent {
  final String? startDate;
  final String? endDate;

  const LoadPaymentStatistics({
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class RequestWithdrawal extends PaymentEvent {
  final double amount;
  final String paymentMethod;
  final String? notes;

  const RequestWithdrawal({
    required this.amount,
    required this.paymentMethod,
    this.notes,
  });

  @override
  List<Object?> get props => [amount, paymentMethod, notes];
}

class RefreshPayments extends PaymentEvent {
  const RefreshPayments();
}

// States
abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {}

class PaymentLoading extends PaymentState {}

class PaymentLoaded extends PaymentState {
  final List<PaymentModel> payments;
  final PaymentSummary summary;
  final Map<String, dynamic> pagination;
  final int currentPage;
  final String? currentSearch;
  final String? currentStatus;

  const PaymentLoaded({
    required this.payments,
    required this.summary,
    required this.pagination,
    required this.currentPage,
    this.currentSearch,
    this.currentStatus,
  });

  @override
  List<Object?> get props => [
        payments,
        summary,
        pagination,
        currentPage,
        currentSearch,
        currentStatus,
      ];

  PaymentLoaded copyWith({
    List<PaymentModel>? payments,
    PaymentSummary? summary,
    Map<String, dynamic>? pagination,
    int? currentPage,
    String? currentSearch,
    String? currentStatus,
  }) {
    return PaymentLoaded(
      payments: payments ?? this.payments,
      summary: summary ?? this.summary,
      pagination: pagination ?? this.pagination,
      currentPage: currentPage ?? this.currentPage,
      currentSearch: currentSearch ?? this.currentSearch,
      currentStatus: currentStatus ?? this.currentStatus,
    );
  }
}

class PaymentDetailsLoaded extends PaymentState {
  final PaymentModel payment;

  const PaymentDetailsLoaded(this.payment);

  @override
  List<Object> get props => [payment];
}

class PaymentStatisticsLoaded extends PaymentState {
  final PaymentSummary statistics;

  const PaymentStatisticsLoaded(this.statistics);

  @override
  List<Object> get props => [statistics];
}

class PaymentExportSuccess extends PaymentState {
  final String fileUrl;

  const PaymentExportSuccess(this.fileUrl);

  @override
  List<Object> get props => [fileUrl];
}

class WithdrawalRequestSuccess extends PaymentState {
  final String message;

  const WithdrawalRequestSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class PaymentError extends PaymentState {
  final String message;

  const PaymentError(this.message);

  @override
  List<Object> get props => [message];
}

// Bloc
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentService _paymentService;

  PaymentBloc(this._paymentService) : super(PaymentInitial()) {
    on<LoadPayments>(_onLoadPayments);
    on<LoadPaymentDetails>(_onLoadPaymentDetails);
    on<ExportPayments>(_onExportPayments);
    on<LoadPaymentStatistics>(_onLoadPaymentStatistics);
    on<RequestWithdrawal>(_onRequestWithdrawal);
    on<RefreshPayments>(_onRefreshPayments);
  }

  Future<void> _onLoadPayments(
    LoadPayments event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      emit(PaymentLoading());

      final result = await _paymentService.getVendorPayments(
        page: event.page,
        limit: event.limit,
        search: event.search,
        status: event.status,
      );

      emit(PaymentLoaded(
        payments: result['payments'] as List<PaymentModel>,
        summary: result['summary'] as PaymentSummary,
        pagination: result['pagination'] as Map<String, dynamic>,
        currentPage: event.page,
        currentSearch: event.search,
        currentStatus: event.status,
      ));
    } catch (e) {
      emit(PaymentError(e.toString()));
    }
  }

  Future<void> _onLoadPaymentDetails(
    LoadPaymentDetails event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      emit(PaymentLoading());

      final payment = await _paymentService.getPaymentDetails(event.paymentId);

      emit(PaymentDetailsLoaded(payment));
    } catch (e) {
      emit(PaymentError(e.toString()));
    }
  }

  Future<void> _onExportPayments(
    ExportPayments event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      emit(PaymentLoading());

      final fileUrl = await _paymentService.exportPayments(
        search: event.search,
        status: event.status,
        format: event.format,
      );

      emit(PaymentExportSuccess(fileUrl));
    } catch (e) {
      emit(PaymentError(e.toString()));
    }
  }

  Future<void> _onLoadPaymentStatistics(
    LoadPaymentStatistics event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      emit(PaymentLoading());

      final statistics = await _paymentService.getPaymentStatistics(
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(PaymentStatisticsLoaded(statistics));
    } catch (e) {
      emit(PaymentError(e.toString()));
    }
  }

  Future<void> _onRequestWithdrawal(
    RequestWithdrawal event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      emit(PaymentLoading());

      final success = await _paymentService.requestWithdrawal(
        amount: event.amount,
        paymentMethod: event.paymentMethod,
        notes: event.notes,
      );

      if (success) {
        emit(const WithdrawalRequestSuccess(
          'Withdrawal request submitted successfully',
        ));
      } else {
        emit(const PaymentError('Failed to submit withdrawal request'));
      }
    } catch (e) {
      emit(PaymentError(e.toString()));
    }
  }

  Future<void> _onRefreshPayments(
    RefreshPayments event,
    Emitter<PaymentState> emit,
  ) async {
    final currentState = state;
    if (currentState is PaymentLoaded) {
      add(LoadPayments(
        page: currentState.currentPage,
        search: currentState.currentSearch,
        status: currentState.currentStatus,
      ));
    }
  }
} 