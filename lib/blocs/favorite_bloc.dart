import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../services/favorite_service.dart';
import 'package:easy_localization/easy_localization.dart';

abstract class FavoriteEvent {}
class LoadFavorites extends FavoriteEvent {}
class AddFavorite extends FavoriteEvent {
  final int productId;
  AddFavorite(this.productId);
}
class RemoveFavorite extends FavoriteEvent {
  final int productId;
  RemoveFavorite(this.productId);
}

abstract class FavoriteState {}
class FavoriteLoading extends FavoriteState {}
class FavoriteLoaded extends FavoriteState {
  final List<int> favoriteIds;
  final List<Product> favoriteProducts;
  FavoriteLoaded({required this.favoriteIds, required this.favoriteProducts});
}
class FavoriteError extends FavoriteState {
  final String message;
  FavoriteError(this.message);
}

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteService service;
  FavoriteBloc(this.service) : super(FavoriteLoading()) {
    on<LoadFavorites>((event, emit) async {
            emit(FavoriteLoading());
      try {
        final ids = await service.fetchFavoriteIds();
        final products = await service.fetchFavoriteProducts();
                        emit(FavoriteLoaded(favoriteIds: ids, favoriteProducts: products));
      } catch (e) {
                emit(FavoriteError('favorite.errorLoading'.tr()));
      }
    });
    on<AddFavorite>((event, emit) async {
            if (state is FavoriteLoaded) {
        try {
          await service.addFavorite(event.productId);
                    add(LoadFavorites());
        } catch (e) {
                    emit(FavoriteError('favorite.errorAdd'.tr()));
        }
      }
    });
    on<RemoveFavorite>((event, emit) async {
            if (state is FavoriteLoaded) {
        try {
          await service.removeFavorite(event.productId);
                    add(LoadFavorites());
        } catch (e) {
                    emit(FavoriteError('favorite.errorRemove'.tr()));
        }
      }
    });
  }
} 