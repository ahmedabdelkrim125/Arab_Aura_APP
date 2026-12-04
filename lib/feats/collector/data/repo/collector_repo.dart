import '../../../../core/network/api_result.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/hub_models.dart';

abstract interface class CollectorRepo {
  Future<ApiResult<List<MicroHub>>> getHubs();

  Future<ApiResult<HubMetrics>> getMetrics();

  Future<ApiResult<List<OrderModel>>> getCollectorOrders();

  Future<ApiResult<String>> consolidate({
    required String packageId,
    required List<String> orderIds,
    String? targetZone,
  });

  Future<ApiResult<String>> assignDriver({
    required String packageId,
    required String driverName,
  });

  Future<ApiResult<List<HubPackage>>> getHubPackages(String hubCode);
}
