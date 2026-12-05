import '../../../../core/network/api_result.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/admin_models.dart';

abstract interface class AdminRepo {
  Future<ApiResult<AdminStats>> getStats();

  Future<ApiResult<AdminAnalytics>> getAnalytics();

  Future<ApiResult<List<UserModel>>> getUsers();

  Future<ApiResult<UserModel>> createUser({
    required String name,
    required String email,
    required String phone,
    required String role,
  });

  Future<ApiResult<UserModel>> updateUser(
    String userId, {
    String? status,
    String? role,
  });

  Future<ApiResult<void>> deleteUser(String userId);

  Future<ApiResult<List<OrderModel>>> getOrders();

  Future<ApiResult<OrderModel>> updateOrder(
    String orderId, {
    String? status,
    String? address,
  });

  Future<ApiResult<void>> deleteOrder(String orderId);

  Future<ApiResult<List<AdminBrand>>> getBrands();

  Future<ApiResult<AdminBrand>> createBrand({
    required String storeName,
    required String contractType,
    required String commissionRate,
  });

  Future<ApiResult<AdminBrand>> updateBrandStatus(
    String brandId,
    String status,
  );
}
