import 'package:dio/dio.dart';
import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/hub_models.dart';
import 'collector_repo.dart';

class CollectorRepoImpl implements CollectorRepo {
  CollectorRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  @override
  Future<ApiResult<List<MicroHub>>> getHubs() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.hubs);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final raw = root['data'];
      if (raw is! List) return const <MicroHub>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(MicroHub.fromJson)
          .toList();
    });
  }

  @override
  Future<ApiResult<HubMetrics>> getMetrics() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.hubMetrics);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      return HubMetrics.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      );
    });
  }

  @override
  Future<ApiResult<List<OrderModel>>> getCollectorOrders() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.collectorOrders);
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
  Future<ApiResult<String>> consolidate({
    required String packageId,
    required List<String> orderIds,
    String? targetZone,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.hubsConsolidate,
        data: {
          'packageId': packageId.trim(),
          'orderIds': orderIds,
          if (targetZone != null && targetZone.isNotEmpty)
            'targetZone': targetZone,
        },
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (root['message'] as String?) ?? 'Consolidated';
    });
  }

  @override
  Future<ApiResult<String>> assignDriver({
    required String packageId,
    required String driverName,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.hubsAssignDriver,
        data: {'packageId': packageId.trim(), 'driverName': driverName.trim()},
      );
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      return (root['message'] as String?) ?? 'Assigned';
    });
  }

  @override
  Future<ApiResult<List<HubPackage>>> getHubPackages(String hubCode) {
    return _caller.call(() async {
      final path = ApiEndpoints.hubPackages.replaceFirst(
        '{hubCode}',
        Uri.encodeComponent(hubCode),
      );
      final res = await _dio.get<dynamic>(path);
      final root = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : const <String, dynamic>{};
      final data = root['data'];
      final raw = data is Map<String, dynamic> ? data['packages'] : data;
      if (raw is! List) return const <HubPackage>[];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(HubPackage.fromJson)
          .toList();
    });
  }
}
