import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../services/subscriptions_service.dart';

// Events
abstract class SubscriptionsEvent extends Equatable {
  const SubscriptionsEvent();

  @override
  List<Object?> get props => [];
}

class LoadVendorSubscriptions extends SubscriptionsEvent {
  const LoadVendorSubscriptions();
}

class LoadSubscriptionPackages extends SubscriptionsEvent {
  const LoadSubscriptionPackages();
}

class LoadSubscriptionPackagesByVendorType extends SubscriptionsEvent {
  final int vendorTypeId;

  const LoadSubscriptionPackagesByVendorType(this.vendorTypeId);

  @override
  List<Object?> get props => [vendorTypeId];
}

class LoadVendorSubscriptionStatus extends SubscriptionsEvent {
  const LoadVendorSubscriptionStatus();
}

class SubscribeToPackage extends SubscriptionsEvent {
  final Map<String, dynamic> subscriptionData;

  const SubscribeToPackage(this.subscriptionData);

  @override
  List<Object?> get props => [subscriptionData];
}

class CancelSubscription extends SubscriptionsEvent {
  final String subscriptionId;
  final String? reason;

  const CancelSubscription(this.subscriptionId, {this.reason});

  @override
  List<Object?> get props => [subscriptionId, reason];
}

class RenewSubscription extends SubscriptionsEvent {
  final String subscriptionId;
  final double? newPrice;

  const RenewSubscription(this.subscriptionId, {this.newPrice});

  @override
  List<Object?> get props => [subscriptionId, newPrice];
}

class UpgradeSubscription extends SubscriptionsEvent {
  final String subscriptionId;
  final int newPackageId;

  const UpgradeSubscription(this.subscriptionId, this.newPackageId);

  @override
  List<Object?> get props => [subscriptionId, newPackageId];
}

// States
abstract class SubscriptionsState extends Equatable {
  const SubscriptionsState();

  @override
  List<Object?> get props => [];
}

class SubscriptionsInitial extends SubscriptionsState {}

class SubscriptionsLoading extends SubscriptionsState {}

class VendorSubscriptionsLoaded extends SubscriptionsState {
  final List<Map<String, dynamic>> subscriptions;

  const VendorSubscriptionsLoaded(this.subscriptions);

  @override
  List<Object?> get props => [subscriptions];
}

class SubscriptionPackagesLoaded extends SubscriptionsState {
  final List<Map<String, dynamic>> packages;

  const SubscriptionPackagesLoaded(this.packages);

  @override
  List<Object?> get props => [packages];
}

class VendorSubscriptionStatusLoaded extends SubscriptionsState {
  final Map<String, dynamic> status;

  const VendorSubscriptionStatusLoaded(this.status);

  @override
  List<Object?> get props => [status];
}

class SubscriptionCreated extends SubscriptionsState {
  final Map<String, dynamic> subscription;

  const SubscriptionCreated(this.subscription);

  @override
  List<Object?> get props => [subscription];
}

class SubscriptionCancelled extends SubscriptionsState {
  final Map<String, dynamic> result;

  const SubscriptionCancelled(this.result);

  @override
  List<Object?> get props => [result];
}

class SubscriptionRenewed extends SubscriptionsState {
  final Map<String, dynamic> result;

  const SubscriptionRenewed(this.result);

  @override
  List<Object?> get props => [result];
}

class SubscriptionUpgraded extends SubscriptionsState {
  final Map<String, dynamic> result;

  const SubscriptionUpgraded(this.result);

  @override
  List<Object?> get props => [result];
}

class SubscriptionsError extends SubscriptionsState {
  final String message;

  const SubscriptionsError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class SubscriptionsBloc extends Bloc<SubscriptionsEvent, SubscriptionsState> {
  final SubscriptionsService _subscriptionsService;

  SubscriptionsBloc(this._subscriptionsService) : super(SubscriptionsInitial()) {
    on<LoadVendorSubscriptions>(_onLoadVendorSubscriptions);
    on<LoadSubscriptionPackages>(_onLoadSubscriptionPackages);
    on<LoadSubscriptionPackagesByVendorType>(_onLoadSubscriptionPackagesByVendorType);
    on<LoadVendorSubscriptionStatus>(_onLoadVendorSubscriptionStatus);
    on<SubscribeToPackage>(_onSubscribeToPackage);
    on<CancelSubscription>(_onCancelSubscription);
    on<RenewSubscription>(_onRenewSubscription);
    on<UpgradeSubscription>(_onUpgradeSubscription);
  }

  Future<void> _onLoadVendorSubscriptions(
    LoadVendorSubscriptions event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final subscriptions = await _subscriptionsService.getVendorSubscriptions();

      emit(VendorSubscriptionsLoaded(subscriptions));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onLoadSubscriptionPackages(
    LoadSubscriptionPackages event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final packages = await _subscriptionsService.getAllSubscriptionPackages();

      emit(SubscriptionPackagesLoaded(packages));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onLoadSubscriptionPackagesByVendorType(
    LoadSubscriptionPackagesByVendorType event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final packages = await _subscriptionsService.getSubscriptionPackagesByVendorType(event.vendorTypeId);

      emit(SubscriptionPackagesLoaded(packages));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onLoadVendorSubscriptionStatus(
    LoadVendorSubscriptionStatus event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final status = await _subscriptionsService.getVendorSubscriptionStatus();

      emit(VendorSubscriptionStatusLoaded(status));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onSubscribeToPackage(
    SubscribeToPackage event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final subscription = await _subscriptionsService.subscribeToPackage(event.subscriptionData);

      emit(SubscriptionCreated(subscription));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onCancelSubscription(
    CancelSubscription event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final result = await _subscriptionsService.cancelSubscription(
        event.subscriptionId,
        reason: event.reason,
      );

      emit(SubscriptionCancelled(result));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onRenewSubscription(
    RenewSubscription event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final result = await _subscriptionsService.renewSubscription(
        event.subscriptionId,
        newPrice: event.newPrice,
      );

      emit(SubscriptionRenewed(result));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }

  Future<void> _onUpgradeSubscription(
    UpgradeSubscription event,
    Emitter<SubscriptionsState> emit,
  ) async {
    try {
      emit(SubscriptionsLoading());

      final result = await _subscriptionsService.upgradeSubscription(
        event.subscriptionId,
        event.newPackageId,
      );

      emit(SubscriptionUpgraded(result));
    } catch (e) {
      emit(SubscriptionsError(e.toString()));
    }
  }
} 