import 'package:dio/dio.dart';

import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../api/products_api.dart';
import '../models/product_category.dart';
import '../models/product_model.dart';
import '../models/product_review_model.dart';
import '../models/products_page.dart';
import '../models/products_response.dart';
import 'products_repo.dart';

class ProductsRepoImpl implements ProductsRepo {
  ProductsRepoImpl(this._api, this._dio, this._caller);

  final ProductsApi _api;
  final Dio _dio;
  final ApiCaller _caller;

  @override
  Future<ApiResult<ProductsPage>> getProducts({
    required int page,
    required int limit,
    required String category,
    String? search,
  }) async {
    final result = await _caller.call(
      () => _api.getProducts(page, limit, category, search),
    );
    return result.fold<ApiResult<ProductsPage>>(
      (failure) => ApiFailure<ProductsPage>(failure),
      (data) => ApiSuccess<ProductsPage>(
        ProductsPage(items: data.items, hasMore: _hasMore(data, page, limit)),
      ),
    );
  }

  @override
  Future<ApiResult<ProductModel>> getProduct(String id) async {
    final result = await _caller.call(() => _api.getProduct(id));
    return result.fold<ApiResult<ProductModel>>(
      (failure) => ApiFailure<ProductModel>(failure),
      (data) => ApiSuccess<ProductModel>(data.product),
    );
  }

  @override
  Future<ApiResult<List<ProductCategory>>> getCategories() async {
    final result = await _caller.call(() => _api.getCategories());
    return result.fold<ApiResult<List<ProductCategory>>>(
      (failure) => ApiFailure<List<ProductCategory>>(failure),
      (data) => ApiSuccess<List<ProductCategory>>(data.categories),
    );
  }

  @override
  Future<ApiResult<List<ProductReviewModel>>> getReviews(String productId) {
    return _caller.call(() async {
      final path = ApiEndpoints.productReviews.replaceFirst(
        '{${ApiPaths.id}}',
        Uri.encodeComponent(productId),
      );
      final res = await _dio.get<dynamic>(path);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final raw = root['data'];
      if (raw is! List) return const <ProductReviewModel>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(ProductReviewModel.fromJson)
          .toList();
    });
  }

  @override
  Future<ApiResult<ProductReviewModel>> addReview(
    String productId, {
    required int rating,
    required String comment,
    String? sizeBought,
  }) {
    return _caller.call(() async {
      final path = ApiEndpoints.productReviews.replaceFirst(
        '{${ApiPaths.id}}',
        Uri.encodeComponent(productId),
      );
      final res = await _dio.post<dynamic>(
        path,
        data: {
          'rating': rating,
          'comment': comment.trim(),
          if (sizeBought != null && sizeBought.isNotEmpty)
            'sizeBought': sizeBought,
        },
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return ProductReviewModel.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  bool _hasMore(ProductsResponse response, int page, int limit) {
    final total = response.total;
    final pages =
        response.totalPages ?? (total == null ? null : (total / limit).ceil());
    if (pages != null) return page < pages;
    return response.items.length >= limit;
  }
}
