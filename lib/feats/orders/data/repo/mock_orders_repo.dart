import 'dart:math';

import '../../../../core/network/api_result.dart';
import '../models/create_order_request.dart';
import '../models/order_model.dart';
import '../models/order_result.dart';
import 'orders_repo.dart';

class MockOrdersRepo implements OrdersRepo {
  @override
  Future<ApiResult<OrderResult>> createOrder(CreateOrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final number = 'AURA-${100000 + Random().nextInt(900000)}';
    return ApiSuccess<OrderResult>(OrderResult(orderNumber: number));
  }

  @override
  Future<ApiResult<List<OrderModel>>> getMyOrders() async =>
      const ApiSuccess(<OrderModel>[]);

  @override
  Future<ApiResult<OrderModel>> getOrder(String idOrNumber) async =>
      ApiSuccess(OrderModel.fromJson(const {}));

  @override
  Future<ApiResult<OrderModel>> updateOrderStatus(
    String idOrNumber, {
    required String status,
    String? driverName,
  }) async => ApiSuccess(OrderModel.fromJson(const {}));

  @override
  Future<ApiResult<String>> verifyOrderOtp(
    String idOrNumber,
    String otpCode,
  ) async => const ApiSuccess('OK');
}
