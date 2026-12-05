import '../../../../core/network/api_result.dart';
import '../models/product_category.dart';
import '../models/product_model.dart';
import '../models/product_review_model.dart';
import '../models/products_page.dart';

abstract interface class ProductsRepo {
  Future<ApiResult<ProductsPage>> getProducts({
    required int page,
    required int limit,
    required String category,
    String? search,
  });

  Future<ApiResult<ProductModel>> getProduct(String id);

  Future<ApiResult<List<ProductCategory>>> getCategories();

  Future<ApiResult<List<ProductReviewModel>>> getReviews(String productId);

  Future<ApiResult<ProductReviewModel>> addReview(
    String productId, {
    required int rating,
    required String comment,
    String? sizeBought,
  });
}
