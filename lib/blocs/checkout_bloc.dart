import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/checkout_models.dart';
import '../services/checkout_service.dart';

// Events
abstract class CheckoutEvent {}

class UpdateFormField extends CheckoutEvent {
  final String field;
  final dynamic value;
  UpdateFormField(this.field, this.value);
}

class ApplyCoupon extends CheckoutEvent {
  final String code;
  final double cartTotal;
  ApplyCoupon(this.code, this.cartTotal);
}

class SubmitOrder extends CheckoutEvent {}

class SubmitOrderWithPaymentMethod extends CheckoutEvent {
  final String paymentMethod;
  SubmitOrderWithPaymentMethod(this.paymentMethod);
}

// States
abstract class CheckoutState {}

class CheckoutInitial extends CheckoutState {
  final CheckoutForm form;
  CheckoutInitial(this.form);
}

class CheckoutLoading extends CheckoutState {}

class CouponApplying extends CheckoutState {}

class CouponApplied extends CheckoutState {
  final CouponResult coupon;
  CouponApplied(this.coupon);
}

class CouponError extends CheckoutState {
  final String message;
  CouponError(this.message);
}

class OrderSubmitting extends CheckoutState {}

class OrderSuccess extends CheckoutState {
  final String orderNumber;
  OrderSuccess(this.orderNumber);
}

class OrderError extends CheckoutState {
  final String message;
  OrderError(this.message);
}

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutForm form;
  CouponResult? couponResult;
  final CheckoutService service;

  CheckoutBloc(this.form, {CheckoutService? checkoutService})
    : service = checkoutService ?? CheckoutService(),
      super(CheckoutInitial(form)) {
    on<UpdateFormField>((event, emit) {
      switch (event.field) {
        case 'name':
          form.name = event.value;
          break;
        case 'phone':
          form.phone = event.value;
          break;
        case 'countryCode':
          form.countryCode = event.value;
          break;
        case 'region':
          form.region = event.value;
          break;
        case 'address':
          form.address = event.value;
          break;
        case 'addressDetails':
          form.addressDetails = event.value;
          break;
        case 'notes':
          form.notes = event.value;
          break;
        case 'paymentMethod':
          form.paymentMethod = event.value;
          break;
        case 'couponCode':
          form.couponCode = event.value;
          break;
        case 'deliveryZoneId':
          form.deliveryZoneId = int.tryParse(event.value);
          break;
        case 'deliveryFee':
          form.deliveryFee = event.value;
          break;
        case 'cartItems':
          form.cartItems = event.value;
          break;
      }
      emit(CheckoutInitial(form));
    });
    on<ApplyCoupon>(_onApplyCoupon);
    on<SubmitOrder>(_onSubmitOrder);
    on<SubmitOrderWithPaymentMethod>(_onSubmitOrderWithPaymentMethod);
  }

  Future<void> _onApplyCoupon(
    ApplyCoupon event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(CouponApplying());
    try {
      final result = await service.validateCoupon(event.code, event.cartTotal);
      if (result.valid) {
        couponResult = result;
        form.couponCode = event.code;
        emit(CouponApplied(result));
      } else {
        emit(CouponError(result.error ?? 'Invalid coupon'));
      }
    } catch (e) {
      emit(CouponError(e.toString()));
    }
  }

  Future<void> _onSubmitOrder(
    SubmitOrder event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(OrderSubmitting());
    try {
      // Require payment method
      if (form.paymentMethod.isEmpty) {
        emit(OrderError(tr('checkout.errorNoPaymentMethod')));
        return;
      }
      print('Sending order data:');
      print('Delivery Address ID: ${form.deliveryAddressId}');
      print('Delivery Zone ID: ${form.deliveryZoneId}');
      print('Delivery Fee: ${form.deliveryFee}');
      print('Payment Method: ${form.paymentMethod}');
      print('Coupon Code: ${form.couponCode}');
      print('Cart Items: ${form.cartItems}');
      final result = await service.createOrder(
        deliveryAddressId: form.deliveryAddressId,
        deliveryZoneId: form.deliveryZoneId,
        deliveryFee: form.deliveryFee.toString(),
        paymentMethod: form.paymentMethod,
        couponCode: form.couponCode,
        cartItems: form.cartItems,
      );
      emit(OrderSuccess(result['orders']?[0]?['order_id']?.toString() ?? ''));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onSubmitOrderWithPaymentMethod(
    SubmitOrderWithPaymentMethod event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(OrderSubmitting());
    try {
      // Require payment method
      if (event.paymentMethod.isEmpty) {
        emit(OrderError(tr('checkout.errorNoPaymentMethod')));
        return;
      }
      final result = await service.createOrder(
        deliveryAddressId: form.deliveryAddressId,
        deliveryZoneId: form.deliveryZoneId,
        deliveryFee: form.deliveryFee.toString(),
        paymentMethod: event.paymentMethod,
        couponCode: form.couponCode,
        cartItems: form.cartItems,
      );
      emit(OrderSuccess(result['orders']?[0]?['order_id']?.toString() ?? ''));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}
