import '../../../../core/network/api_result.dart';
import '../models/create_order_request.dart';
import '../models/order_result.dart';

abstract interface class OrdersRepo {
  Future<ApiResult<OrderResult>> createOrder(CreateOrderRequest request);
}
