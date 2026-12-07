import 'package:dio/dio.dart';

import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/driver_models.dart';
import 'driver_repo.dart';

class DriverRepoImpl implements DriverRepo {
  DriverRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  @override
  Future<ApiResult<List<OrderModel>>> getDeliveries() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.driverDeliveries);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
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
  Future<ApiResult<DriverMetrics>> getMetrics() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.driverMetrics);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return DriverMetrics.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<String>> updateLocation({
    required double lat,
    required double lng,
    required bool isOnline,
  }) {
    return _caller.call(() async {
      final res = await _dio.put<dynamic>(
        ApiEndpoints.driverLocation,
        data: {'lat': lat, 'lng': lng, 'isOnline': isOnline},
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (root['message'] as String?) ?? 'Location updated';
    });
  }
}
