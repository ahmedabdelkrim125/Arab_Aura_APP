import 'package:dio/dio.dart';

import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../models/create_order_request.dart';
import '../models/order_model.dart';
import '../models/order_result.dart';
import 'orders_repo.dart';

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

  @override
  Future<ApiResult<List<OrderModel>>> getMyOrders() {
    return _caller.call(() async {
      final response = await _dio.get<dynamic>(ApiEndpoints.myOrders);
      final root = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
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
  Future<ApiResult<OrderModel>> getOrder(String idOrNumber) {
    return _caller.call(() async {
      final path = ApiEndpoints.orderDetails.replaceFirst(
        '{${ApiPaths.orderId}}',
        Uri.encodeComponent(idOrNumber.trim()),
      );
      final response = await _dio.get<dynamic>(path);
      final root = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return OrderModel.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<OrderModel>> updateOrderStatus(
    String idOrNumber, {
    required String status,
    String? driverName,
  }) {
    return _caller.call(() async {
      final path = ApiEndpoints.orderStatus.replaceFirst(
        '{${ApiPaths.orderId}}',
        Uri.encodeComponent(idOrNumber.trim()),
      );
      final response = await _dio.put<dynamic>(
        path,
        data: {
          'status': status,
          if (driverName != null && driverName.isNotEmpty)
            'driverName': driverName,
        },
      );
      final root = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return OrderModel.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<String>> verifyOrderOtp(String idOrNumber, String otpCode) {
    return _caller.call(() async {
      final path = ApiEndpoints.verifyOrderOtp.replaceFirst(
        '{${ApiPaths.orderId}}',
        Uri.encodeComponent(idOrNumber.trim()),
      );
      final response = await _dio.post<dynamic>(
        path,
        data: {'otpCode': otpCode.trim()},
      );
      final root = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (root['message'] as String?) ?? '';
    });
  }
}
