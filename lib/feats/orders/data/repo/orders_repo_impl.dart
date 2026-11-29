import 'package:dio/dio.dart';

import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../models/create_order_request.dart';
import '../models/order_result.dart';
import 'orders_repo.dart';

/// Real implementation: `POST /orders`. Goes through the shared Dio instance,
/// so the bearer token, retries and error mapping all apply.
class OrdersRepoImpl implements OrdersRepo {
  OrdersRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  @override
  Future<ApiResult<OrderResult>> createOrder(CreateOrderRequest request) {
    return _caller.call(() async {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.orders,
        data: request.toJson(),
      );
      return OrderResult.fromJson(response.data);
    });
  }
}
