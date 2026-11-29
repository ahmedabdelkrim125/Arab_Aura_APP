import '../../../../core/errors/failure.dart';
import '../models/product_category.dart';
import '../models/product_model.dart';

enum ProductsStatus { initial, loading, success, loadingMore, failure }

class ProductsState {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.items = const <ProductModel>[],
    this.categories = const <ProductCategory>[ProductCategory.all],
    this.category = ProductCategory.all,
    this.query = '',
    this.page = 0,
    this.hasMore = true,
    this.failure,
  });

  final ProductsStatus status;
  final List<ProductModel> items;
  final List<ProductCategory> categories;
  final ProductCategory category;
  final String query;
  final int page;
  final bool hasMore;
  final Failure? failure;

  ProductsState copyWith({
    ProductsStatus? status,
    List<ProductModel>? items,
    List<ProductCategory>? categories,
    ProductCategory? category,
    String? query,
    int? page,
    bool? hasMore,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      items: items ?? this.items,
      categories: categories ?? this.categories,
      category: category ?? this.category,
      query: query ?? this.query,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}
