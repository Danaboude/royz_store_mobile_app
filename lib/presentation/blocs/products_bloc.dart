import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../core/models/product_model.dart';
import '../services/products_service.dart';

// Events
abstract class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductsEvent {
  final int page;
  final String search;
  final String? category;
  final String? status;

  const LoadProducts({
    this.page = 1,
    this.search = '',
    this.category,
    this.status,
  });

  @override
  List<Object?> get props => [page, search, category, status];
}

class LoadMoreProducts extends ProductsEvent {
  const LoadMoreProducts();
}

class RefreshProducts extends ProductsEvent {
  const RefreshProducts();
}

class SearchProducts extends ProductsEvent {
  final String query;

  const SearchProducts(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterProducts extends ProductsEvent {
  final String? category;
  final String? status;

  const FilterProducts({this.category, this.status});

  @override
  List<Object?> get props => [category, status];
}

class CreateProduct extends ProductsEvent {
  final Map<String, dynamic> productData;

  const CreateProduct(this.productData);

  @override
  List<Object?> get props => [productData];
}

class UpdateProduct extends ProductsEvent {
  final String productId;
  final Map<String, dynamic> productData;

  const UpdateProduct(this.productId, this.productData);

  @override
  List<Object?> get props => [productId, productData];
}

class DeleteProduct extends ProductsEvent {
  final String productId;

  const DeleteProduct(this.productId);

  @override
  List<Object?> get props => [productId];
}

class RestoreProduct extends ProductsEvent {
  final String productId;

  const RestoreProduct(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ToggleProductStatus extends ProductsEvent {
  final String productId;
  final String status;

  const ToggleProductStatus(this.productId, this.status);

  @override
  List<Object?> get props => [productId, status];
}

// States
abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<ProductModel> products;
  final Map<String, dynamic>? summary;
  final int total;
  final int currentPage;
  final int totalPages;
  final bool hasMore;
  final String? searchQuery;
  final String? categoryFilter;
  final String? statusFilter;

  const ProductsLoaded({
    required this.products,
    this.summary,
    required this.total,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
    this.searchQuery,
    this.categoryFilter,
    this.statusFilter,
  });

  @override
  List<Object?> get props => [
    products,
    summary,
    total,
    currentPage,
    totalPages,
    hasMore,
    searchQuery,
    categoryFilter,
    statusFilter,
  ];

  ProductsLoaded copyWith({
    List<ProductModel>? products,
    Map<String, dynamic>? summary,
    int? total,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? searchQuery,
    String? categoryFilter,
    String? statusFilter,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      summary: summary ?? this.summary,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }
}

class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProductActionLoading extends ProductsState {
  final String action;
  final String productId;

  const ProductActionLoading(this.action, this.productId);

  @override
  List<Object?> get props => [action, productId];
}

class ProductActionSuccess extends ProductsState {
  final String action;
  final String message;

  const ProductActionSuccess(this.action, this.message);

  @override
  List<Object?> get props => [action, message];
}

// BLoC
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductsService _productsService;

  ProductsBloc(this._productsService) : super(ProductsInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
    on<RefreshProducts>(_onRefreshProducts);
    on<SearchProducts>(_onSearchProducts);
    on<FilterProducts>(_onFilterProducts);
    on<CreateProduct>(_onCreateProduct);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);
    on<RestoreProduct>(_onRestoreProduct);
    on<ToggleProductStatus>(_onToggleProductStatus);
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductsLoading());

      final result = await _productsService.getVendorProducts(
        page: event.page,
        limit: 20,
        search: event.search,
        category: event.category,
        status: event.status,
      );

      if (result['products'] != null) {
        final productsData = result['products'] as List;
        final total = result['total'] as int;
        final currentPage = result['page'] as int;
        final totalPages = result['totalPages'] as int;
        final hasMore = currentPage < totalPages;

        // Convert JSON data to ProductModel objects
        final products = productsData.map((productData) => 
          ProductModel.fromJson(productData as Map<String, dynamic>)
        ).toList();

                // Calculate summary
        final summary = _productsService.calculateSummary(products);

        emit(
          ProductsLoaded(
            products: products,
            summary: summary,
            total: total,
            currentPage: currentPage,
            totalPages: totalPages,
            hasMore: hasMore,
            searchQuery: event.search,
            categoryFilter: event.category,
            statusFilter: event.status,
          ),
        );
      } else {
        emit(ProductsError('No products data found'));
      }
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is ProductsLoaded && currentState.hasMore) {
        final result = await _productsService.getVendorProducts(
          page: currentState.currentPage + 1,
          limit: 20,
          search: currentState.searchQuery ?? '',
          category: currentState.categoryFilter,
          status: currentState.statusFilter,
        );

        if (result['products'] != null) {
          final newProductsData = result['products'] as List;
          final total = result['total'] as int;
          final currentPage = result['page'] as int;
          final totalPages = result['totalPages'] as int;
          final hasMore = currentPage < totalPages;

          // Convert JSON data to ProductModel objects
          final newProducts = newProductsData.map((productData) => 
            ProductModel.fromJson(productData as Map<String, dynamic>)
          ).toList();

          // Calculate summary with all products
          final allProducts = [...currentState.products, ...newProducts];
          final summary = _productsService.calculateSummary(allProducts);

          emit(
            ProductsLoaded(
              products: allProducts,
              summary: summary,
              total: total,
              currentPage: currentPage,
              totalPages: totalPages,
              hasMore: hasMore,
              searchQuery: currentState.searchQuery,
              categoryFilter: currentState.categoryFilter,
              statusFilter: currentState.statusFilter,
            ),
          );
        } else {
          emit(ProductsError('No more products data found'));
        }
      }
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<ProductsState> emit,
  ) async {
    add(const LoadProducts());
  }

  Future<void> _onSearchProducts(
    SearchProducts event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductsLoading());

      final result = await _productsService.getVendorProducts(
        page: 1,
        limit: 20,
        search: event.query,
      );

      if (result['products'] != null) {
        final productsData = result['products'] as List;
        final total = result['total'] as int;
        final currentPage = result['page'] as int;
        final totalPages = result['totalPages'] as int;
        final hasMore = currentPage < totalPages;

        // Convert JSON data to ProductModel objects
        final products = productsData.map((productData) => 
          ProductModel.fromJson(productData as Map<String, dynamic>)
        ).toList();

        // Calculate summary
        final summary = _productsService.calculateSummary(products);

        emit(
          ProductsLoaded(
            products: products,
            summary: summary,
            total: total,
            currentPage: currentPage,
            totalPages: totalPages,
            hasMore: hasMore,
            searchQuery: event.query,
          ),
        );
      } else {
        emit(ProductsError('No products data found'));
      }
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onFilterProducts(
    FilterProducts event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductsLoading());

      final currentState = state;
      final searchQuery = currentState is ProductsLoaded
          ? currentState.searchQuery
          : '';

      final result = await _productsService.getVendorProducts(
        page: 1,
        limit: 20,
        search: searchQuery ?? '',
        category: event.category,
        status: event.status,
      );

      if (result['products'] != null) {
        final productsData = result['products'] as List;
        final total = result['total'] as int;
        final currentPage = result['page'] as int;
        final totalPages = result['totalPages'] as int;
        final hasMore = currentPage < totalPages;

        // Convert JSON data to ProductModel objects
        final products = productsData.map((productData) => 
          ProductModel.fromJson(productData as Map<String, dynamic>)
        ).toList();

        // Calculate summary
        final summary = _productsService.calculateSummary(products);

        emit(
          ProductsLoaded(
            products: products,
            summary: summary,
            total: total,
            currentPage: currentPage,
            totalPages: totalPages,
            hasMore: hasMore,
            searchQuery: searchQuery,
            categoryFilter: event.category,
            statusFilter: event.status,
          ),
        );
      } else {
        emit(ProductsError('No products data found'));
      }
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onCreateProduct(
    CreateProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductActionLoading('create', ''));
      
      await _productsService.createVendorProduct(event.productData);
      
      emit(ProductActionSuccess('create', 'Product created successfully'));
      
      // Refresh the products list
      add(const RefreshProducts());
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onUpdateProduct(
    UpdateProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductActionLoading('update', event.productId));
      
      await _productsService.updateVendorProduct(event.productId, event.productData);
      
      emit(ProductActionSuccess('update', 'Product updated successfully'));
      
      // Refresh the products list
      add(const RefreshProducts());
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(
    DeleteProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductActionLoading('delete', event.productId));
      
      await _productsService.deleteVendorProduct(event.productId);
      
      emit(ProductActionSuccess('delete', 'Product deleted successfully'));
      
      // Refresh the products list
      add(const RefreshProducts());
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onRestoreProduct(
    RestoreProduct event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductActionLoading('restore', event.productId));
      
      await _productsService.restoreVendorProduct(event.productId);
      
      emit(ProductActionSuccess('restore', 'Product restored successfully'));
      
      // Refresh the products list
      add(const RefreshProducts());
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onToggleProductStatus(
    ToggleProductStatus event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      emit(ProductActionLoading('toggle_status', event.productId));
      
      await _productsService.toggleProductStatus(event.productId, event.status);
      
      emit(ProductActionSuccess('toggle_status', 'Product status updated successfully'));
      
      // Refresh the products list
      add(const RefreshProducts());
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }
}
