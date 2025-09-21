import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/cart_item.dart';
import '../services/dio_client.dart';
import 'dart:async';

// Helper to print long strings in chunks
void printLongString(String text) {
  const int chunkSize = 800;
  for (var i = 0; i < text.length; i += chunkSize) {
      }
}

// Events
abstract class CartEvent {}
class LoadCart extends CartEvent {}
class UpdateQuantity extends CartEvent {
  final int productId;
  final int quantity;
  UpdateQuantity(this.productId, this.quantity);
}
class RemoveItem extends CartEvent {
  final int productId;
  RemoveItem(this.productId);
}
class AddToCart extends CartEvent {
  final int productId;
  final int quantity;
  final Completer<String?>? completer;
  AddToCart(this.productId, {this.completer, this.quantity = 1});
}
class ClearCart extends CartEvent {}

// States
abstract class CartState {}
class CartLoading extends CartState {}
class CartLoaded extends CartState {
  final List<CartItem> items;
  final double total;
  CartLoaded(this.items, this.total);
}
class CartError extends CartState {
  final String message;
  CartError(this.message);
}

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartLoading()) {
    on<LoadCart>(_onLoadCart);
    on<UpdateQuantity>(_onUpdateQuantity);
    on<RemoveItem>(_onRemoveItem);
    on<AddToCart>(_onAddToCart);
    on<ClearCart>(_onClearCart);
  }

  Future<void> _onLoadCart(LoadCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      final res = await DioClient.instance.get('/carts');
      final data = res.data;
      final items = (data['items'] as List?)?.map((e) => CartItem.fromJson(e)).toList() ?? [];
      final total = double.tryParse(data['total'].toString()) ?? 0.0;
      emit(CartLoaded(items, total));
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 401) {
        emit(CartError('cart.unauthorized'.tr()));
      } else {
        emit(CartError('common.loading'.tr()));
      }
    }
  }

  Future<void> _onUpdateQuantity(UpdateQuantity event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      await DioClient.instance.put('/carts/item/${event.productId}', data: {"quantity": event.quantity});
      add(LoadCart());
    } catch (e) {
      emit(CartError('cart.itemUpdated'.tr()));
    }
  }

  Future<void> _onRemoveItem(RemoveItem event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      await DioClient.instance.delete('/carts/item/${event.productId}');
      add(LoadCart());
    } catch (e) {
      emit(CartError('cart.itemUpdated'.tr()));
    }
  }

  Future<void> _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      final response = await DioClient.instance.post('/carts/add', data: {"product_id": event.productId, "quantity": event.quantity});
      final message = response.data['message'] ?? 'cart.itemAdded'.tr();
      event.completer?.complete(message);
      add(LoadCart());
    } catch (e) {
      final errorMsg = e is DioException && e.response?.data['error'] != null
          ? e.response?.data['error']
          : 'cart.itemAdded'.tr();
      event.completer?.complete(errorMsg);
      emit(CartError(errorMsg));
    }
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      await DioClient.instance.delete('/carts/clear');
      add(LoadCart());
    } catch (e) {
      emit(CartError('cart.clearCart'.tr()));
    }
  }
} 