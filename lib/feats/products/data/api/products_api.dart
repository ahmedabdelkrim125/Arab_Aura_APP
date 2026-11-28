import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/categories_response.dart';
import '../models/product_response.dart';
import '../models/products_response.dart';

part 'products_api.g.dart';

@RestApi()
abstract class ProductsApi {
  factory ProductsApi(Dio dio, {String? baseUrl}) = _ProductsApi;

  @GET(ApiEndpoints.products)
  Future<ProductsResponse> getProducts(
    @Query(ApiQueries.page) int page,
    @Query(ApiQueries.limit) int limit,
    @Query(ApiQueries.category) String? category,
    @Query(ApiQueries.search) String? search,
  );

  @GET(ApiEndpoints.productDetails)
  Future<ProductResponse> getProduct(@Path(ApiPaths.id) String id);

  @GET(ApiEndpoints.productCategories)
  Future<CategoriesResponse> getCategories();
}
