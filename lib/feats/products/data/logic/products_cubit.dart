import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product_category.dart';
import '../models/product_model.dart';
import '../repo/products_repo.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._repo) : super(const ProductsState());

  static const int pageSize = 20;

  final ProductsRepo _repo;
  int _requestId = 0;

  Future<void> load() async {
    unawaited(_loadCategories());
    await _fetchFirstPage();
  }

  Future<void> refresh() async {
    unawaited(_loadCategories());
    await _fetchFirstPage(keepItems: true);
  }

  Future<void> retry() => _fetchFirstPage();

  Future<void> selectCategory(ProductCategory category) async {
    if (category == state.category) return;
    emit(state.copyWith(category: category));
    await _fetchFirstPage();
  }

  Future<void> search(String value) async {
    final query = value.trim();
    if (query == state.query) return;
    emit(state.copyWith(query: query));
    await _fetchFirstPage();
  }

  Future<void> loadMore() async {
    if (state.status != ProductsStatus.success || !state.hasMore) return;
    final id = _requestId;
    final nextPage = state.page + 1;
    emit(state.copyWith(status: ProductsStatus.loadingMore));
    final result = await _repo.getProducts(
      page: nextPage,
      limit: pageSize,
      category: state.category.id,
      search: state.query.isEmpty ? null : state.query,
    );
    if (isClosed || id != _requestId) return;
    result.fold<void>(
      (failure) => emit(state.copyWith(status: ProductsStatus.success)),
      (data) {
        final existingIds = state.items.map((p) => p.id).toSet();
        final uniqueNew = data.items.where(
          (p) => p.id.isEmpty || existingIds.add(p.id),
        );
        emit(
          state.copyWith(
            status: ProductsStatus.success,
            items: <ProductModel>[...state.items, ...uniqueNew],
            page: nextPage,
            hasMore: data.hasMore,
          ),
        );
      },
    );
  }

  Future<void> _loadCategories() async {
    final result = await _repo.getCategories();
    if (isClosed) return;
    result.fold<void>((failure) {}, (loaded) {
      final categories = <ProductCategory>[
        ProductCategory.all,
        ...loaded.where((category) => category.id != ProductCategory.all.id),
      ];
      emit(state.copyWith(categories: categories));
    });
  }

  Future<void> _fetchFirstPage({bool keepItems = false}) async {
    final id = ++_requestId;
    if (!keepItems) {
      emit(
        state.copyWith(
          status: ProductsStatus.loading,
          items: const <ProductModel>[],
          page: 0,
          hasMore: true,
          clearFailure: true,
        ),
      );
    }
    final result = await _repo.getProducts(
      page: 1,
      limit: pageSize,
      category: state.category.id,
      search: state.query.isEmpty ? null : state.query,
    );
    if (isClosed || id != _requestId) return;
    result.fold<void>(
      (failure) {
        if (keepItems) return;
        emit(state.copyWith(status: ProductsStatus.failure, failure: failure));
      },
      (data) => emit(
        state.copyWith(
          status: ProductsStatus.success,
          items: data.items,
          page: 1,
          hasMore: data.hasMore,
          clearFailure: true,
        ),
      ),
    );
  }
}
