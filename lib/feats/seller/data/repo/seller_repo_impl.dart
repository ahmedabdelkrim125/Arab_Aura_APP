import 'package:dio/dio.dart';

import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../products/data/models/product_model.dart';
import '../models/seller_models.dart';
import 'seller_repo.dart';

class SellerRepoImpl implements SellerRepo {
  SellerRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  @override
  Future<ApiResult<SellerMetrics>> getMetrics() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.sellerMetrics);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return SellerMetrics.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<List<OrderModel>>> getOrders() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.sellerOrders);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final raw = root['data'];
      if (raw is! List) return const <OrderModel>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(OrderModel.fromJson)
          .toList();
    });
  }

  @override
  Future<ApiResult<List<ProductModel>>> getProducts() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.sellerProducts);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final raw = root['data'];
      if (raw is! List) return const <ProductModel>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList();
    });
  }

  @override
  Future<ApiResult<ProductModel>> createProduct({
    required String titleAr,
    required String titleEn,
    required String category,
    required num price,
    num? oldPrice,
    required int stock,
    required String imageUrl,
    required String descriptionAr,
    List<String> sizes = const [],
    List<String> colors = const [],
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.products,
        data: {
          'titleAr': titleAr.trim(),
          if (titleEn.trim().isNotEmpty) 'titleEn': titleEn.trim(),
          'category': category.trim(),
          'price': price,
          if (oldPrice != null && oldPrice > 0) 'oldPrice': oldPrice,
          'stock': stock,
          'image': imageUrl.trim(),
          if (descriptionAr.trim().isNotEmpty)
            'descriptionAr': descriptionAr.trim(),
          if (sizes.isNotEmpty) 'sizes': sizes,
          if (colors.isNotEmpty) 'colors': colors,
        },
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return ProductModel.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<ProductModel>> updateProduct(
    String productId, {
    num? price,
    int? stock,
    String? titleAr,
  }) {
    return _caller.call(() async {
      final path = ApiEndpoints.productDetails.replaceFirst(
        '{${ApiPaths.id}}',
        Uri.encodeComponent(productId),
      );
      final res = await _dio.put<dynamic>(
        path,
        data: {
          if (price != null) 'price': price,
          if (stock != null) 'stock': stock,
          if (titleAr != null && titleAr.trim().isNotEmpty)
            'titleAr': titleAr.trim(),
        },
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return ProductModel.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<void>> deleteProduct(String productId) {
    return _caller.call(() async {
      final path = ApiEndpoints.productDetails.replaceFirst(
        '{${ApiPaths.id}}',
        Uri.encodeComponent(productId),
      );
      await _dio.delete<dynamic>(path);
    });
  }

  @override
  Future<ApiResult<List<ProductModel>>> scrapeSocial({
    required String platform,
    required String profileUrl,
    required bool consentAgreed,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.sellerScrapeSocial,
        data: {
          'platform': platform,
          'profileUrl': profileUrl.trim(),
          'consentAgreed': consentAgreed,
        },
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      final raw = data is Map<String, dynamic> ? data['products'] : data;
      if (raw is! List) return const <ProductModel>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList();
    });
  }
}
