import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../services/categories_service.dart';

// Events
abstract class CategoriesEvent {}

class LoadCategories extends CategoriesEvent {}

class LoadProducts extends CategoriesEvent {
  final int page;
  final int? categoryId;
  final String? searchQuery;
  final String? orderBy;
  final int? limit;
  
  LoadProducts({
    this.page = 1,
    this.categoryId,
    this.searchQuery,
    this.orderBy,
    this.limit,
  });
}

class LoadMoreProducts extends CategoriesEvent {
  final int? categoryId;
  final String? searchQuery;
  final String? orderBy;
  final int? limit;
  
  LoadMoreProducts({
    this.categoryId,
    this.searchQuery,
    this.orderBy,
    this.limit,
  });
}

class RefreshProducts extends CategoriesEvent {
  final int? categoryId;
  final String? searchQuery;
  final String? orderBy;
  final int? limit;
  
  RefreshProducts({
    this.categoryId,
    this.searchQuery,
    this.orderBy,
    this.limit,
  });
}

// States
abstract class CategoriesState {}

class CategoriesLoading extends CategoriesState {}

class CategoriesLoaded extends CategoriesState {
  final List<Map<String, dynamic>> categories;
  
  CategoriesLoaded({required this.categories});
}

class CategoriesError extends CategoriesState {
  final String message;
  
  CategoriesError(this.message);
}

// Products States
abstract class ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final int currentPage;
  final bool hasMore;
  final int total;
  
  ProductsLoaded({
    required this.products,
    required this.currentPage,
    required this.hasMore,
    required this.total,
  });
}

class ProductsError extends ProductsState {
  final String message;
  
  ProductsError(this.message);
}

class ProductsLoadingMore extends ProductsState {
  final List<Product> products;
  final int currentPage;
  final bool hasMore;
  final int total;
  
  ProductsLoadingMore({
    required this.products,
    required this.currentPage,
    required this.hasMore,
    required this.total,
  });
}

// Bloc
class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final CategoriesService _service = CategoriesService();
  
  CategoriesBloc() : super(CategoriesLoading()) {
    on<LoadCategories>(_onLoadCategories);
  }
  
  Future<void> _onLoadCategories(LoadCategories event, Emitter<CategoriesState> emit) async {
        emit(CategoriesLoading());
    try {
            final categories = await _service.fetchCategories();
                  emit(CategoriesLoaded(categories: categories));
    } catch (e) {
            emit(CategoriesError(e.toString()));
    }
  }
}

class ProductsBloc extends Bloc<CategoriesEvent, ProductsState> {
  final CategoriesService _service = CategoriesService();
  
  ProductsBloc() : super(ProductsLoading()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
    on<RefreshProducts>(_onRefreshProducts);
  }
  
  void _onLoadProducts(LoadProducts event, Emitter<ProductsState> emit) async {
    try {
            emit(ProductsLoading());
      
      final result = await _service.fetchProductsWithPagination(
        page: 1,
        limit: event.limit ?? 16,
        searchQuery: event.searchQuery,
        orderBy: event.orderBy,
        categoryId: event.categoryId,
      );
      
                  emit(ProductsLoaded(
        products: result['products'],
        hasMore: result['hasMore'],
        currentPage: result['page'],
        total: result['total'],
      ));
    } catch (e) {
            emit(ProductsError(e.toString()));
    }
  }
  
  Future<void> _onLoadMoreProducts(LoadMoreProducts event, Emitter<ProductsState> emit) async {
            if (state is ProductsLoaded) {
      final currentState = state as ProductsLoaded;
            if (!currentState.hasMore) {
                return;
      }
      
            emit(ProductsLoadingMore(
        products: currentState.products,
        currentPage: currentState.currentPage,
        hasMore: currentState.hasMore,
        total: currentState.total,
      ));
      
      try {
        final nextPage = currentState.currentPage + 1;
                final result = await _service.fetchProductsWithPagination(
          page: nextPage,
          categoryId: event.categoryId,
          searchQuery: event.searchQuery,
          orderBy: event.orderBy,
          limit: event.limit ?? 16,
        );
        
                final newProducts = [...currentState.products, ...(result['products'] as List<Product>)];
        
                emit(ProductsLoaded(
          products: newProducts,
          currentPage: result['page'],
          hasMore: result['hasMore'],
          total: result['total'],
        ));
      } catch (e) {
                emit(ProductsError(e.toString()));
      }
    } else {
          }
  }
  
  Future<void> _onRefreshProducts(RefreshProducts event, Emitter<ProductsState> emit) async {
    emit(ProductsLoading());
    try {
      final result = await _service.fetchProductsWithPagination(
        page: 1,
        categoryId: event.categoryId,
        searchQuery: event.searchQuery,
        orderBy: event.orderBy,
        limit: event.limit ?? 16,
      );
      
      emit(ProductsLoaded(
        products: result['products'],
        currentPage: result['page'],
        hasMore: result['hasMore'],
        total: result['total'],
      ));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }
} 