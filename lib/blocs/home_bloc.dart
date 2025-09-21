import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/dio_client.dart';

abstract class HomeEvent {}
class HomeLoadEvent extends HomeEvent {}

abstract class HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final List<Map<String, dynamic>> banners;
  final List<Category> categories;
  final List<Product> bestSellingProducts;
  final List<Product> newProducts;
  final List<Product> dealProducts;
  HomeLoaded({
    required this.banners,
    required this.categories,
    required this.bestSellingProducts,
    required this.newProducts,
    required this.dealProducts,
  });
}
class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final Dio _dio = DioClient.instance;
  HomeBloc() : super(HomeLoading()) {
    on<HomeLoadEvent>((event, emit) async {
      emit(HomeLoading());
      try {
        final homeRes = await _dio.get('/home');
        final banners = List<Map<String, dynamic>>.from(homeRes.data['banners'] ?? []);
        final categories = (homeRes.data['categories'] as List?)?.map((e) => Category.fromJson(e)).toList() ?? [];
        final bestRes = await _dio.get('/products/best-selling');
        final bestSellingProducts = (bestRes.data['products'] as List?)?.map((e) => Product.fromJson(e)).toList() ?? [];
        final newRes = await _dio.get('/products/new');
        final newProducts = (newRes.data['products'] as List?)?.map((e) => Product.fromJson(e)).toList() ?? [];
        final dealRes = await _dio.get('/products/deals');
        final dealProducts = (dealRes.data['products'] as List?)?.map((e) => Product.fromJson(e)).toList() ?? [];
        emit(HomeLoaded(
          banners: banners,
          categories: categories,
          bestSellingProducts: bestSellingProducts,
          newProducts: newProducts,
          dealProducts: dealProducts,
        ));
      } catch (e) {
        emit(HomeError(e.toString()));
      }
    });
  }
} 