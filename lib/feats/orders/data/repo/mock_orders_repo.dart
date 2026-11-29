import 'dart:math';

import '../../../../core/network/api_result.dart';
import '../models/create_order_request.dart';
import '../models/order_result.dart';
import 'orders_repo.dart';

/// Stand-in used while the orders endpoint isn't wired to the app yet.
/// It never touches the network: it waits a moment and returns a fake order.
class MockOrdersRepo implements OrdersRepo {
  @override
  Future<ApiResult<OrderResult>> createOrder(CreateOrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final number = 'AURA-${100000 + Random().nextInt(900000)}';
    return ApiSuccess<OrderResult>(OrderResult(orderNumber: number));
  }
}
