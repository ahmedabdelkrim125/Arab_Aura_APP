import '../../../../core/network/api_result.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../products/data/models/product_model.dart';
import '../models/seller_models.dart';

abstract interface class SellerRepo {
  Future<ApiResult<SellerMetrics>> getMetrics();

  Future<ApiResult<List<OrderModel>>> getOrders();

  Future<ApiResult<List<ProductModel>>> getProducts();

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
  });

  Future<ApiResult<ProductModel>> updateProduct(
    String productId, {
    num? price,
    int? stock,
    String? titleAr,
  });

  Future<ApiResult<void>> deleteProduct(String productId);

  Future<ApiResult<List<ProductModel>>> scrapeSocial({
    required String platform,
    required String profileUrl,
    required bool consentAgreed,
  });
}
