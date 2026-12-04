import '../../../../core/network/api_result.dart';
import '../models/create_order_request.dart';
import '../models/order_model.dart';
import '../models/order_result.dart';

abstract interface class OrdersRepo {
  Future<ApiResult<OrderResult>> createOrder(CreateOrderRequest request);

  Future<ApiResult<List<OrderModel>>> getMyOrders();

  Future<ApiResult<OrderModel>> getOrder(String idOrNumber);

  Future<ApiResult<OrderModel>> updateOrderStatus(
    String idOrNumber, {
    required String status,
    String? driverName,
  });

  Future<ApiResult<String>> verifyOrderOtp(String idOrNumber, String otpCode);
}
