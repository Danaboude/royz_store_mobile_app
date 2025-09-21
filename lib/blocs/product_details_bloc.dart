import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/product.dart';
import '../models/product_media.dart';
import '../services/product_details_service.dart';

// Events
abstract class ProductDetailsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProductDetails extends ProductDetailsEvent {
  final int productId;
  LoadProductDetails(this.productId);
  @override
  List<Object?> get props => [productId];
}

class LoadProductMedia extends ProductDetailsEvent {
  final int productId;
  LoadProductMedia(this.productId);
  @override
  List<Object?> get props => [productId];
}

// Combined State
class ProductDetailsFullState extends Equatable {
  final Product? product;
  final List<ProductMedia>? mediaList;
  final bool loadingProduct;
  final bool loadingMedia;
  final String? errorProduct;
  final String? errorMedia;

  const ProductDetailsFullState({
    this.product,
    this.mediaList,
    this.loadingProduct = false,
    this.loadingMedia = false,
    this.errorProduct,
    this.errorMedia,
  });

  ProductDetailsFullState copyWith({
    Product? product,
    List<ProductMedia>? mediaList,
    bool? loadingProduct,
    bool? loadingMedia,
    String? errorProduct,
    String? errorMedia,
  }) {
    return ProductDetailsFullState(
      product: product ?? this.product,
      mediaList: mediaList ?? this.mediaList,
      loadingProduct: loadingProduct ?? this.loadingProduct,
      loadingMedia: loadingMedia ?? this.loadingMedia,
      errorProduct: errorProduct,
      errorMedia: errorMedia,
    );
  }

  @override
  List<Object?> get props => [product, mediaList, loadingProduct, loadingMedia, errorProduct, errorMedia];
}

// Bloc
class ProductDetailsBloc extends Bloc<ProductDetailsEvent, ProductDetailsFullState> {
  final ProductDetailsService service;
  ProductDetailsBloc({required this.service}) : super(const ProductDetailsFullState(loadingProduct: true, loadingMedia: true)) {
    on<LoadProductDetails>((event, emit) async {
      emit(state.copyWith(loadingProduct: true, errorProduct: null));
      try {
        final product = await service.fetchProductDetails(event.productId);
        emit(state.copyWith(product: product, loadingProduct: false));
      } catch (e) {
        emit(state.copyWith(errorProduct: e.toString(), loadingProduct: false));
      }
    });
    on<LoadProductMedia>((event, emit) async {
      emit(state.copyWith(loadingMedia: true, errorMedia: null));
      try {
        final mediaList = await service.fetchProductMedia(event.productId);
        emit(state.copyWith(mediaList: mediaList, loadingMedia: false));
      } catch (e) {
        emit(state.copyWith(errorMedia: e.toString(), loadingMedia: false));
      }
    });
  }
} 