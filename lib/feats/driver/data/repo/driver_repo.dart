import '../../../../core/network/api_result.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/driver_models.dart';

abstract interface class DriverRepo {
  Future<ApiResult<List<OrderModel>>> getDeliveries();

  Future<ApiResult<DriverMetrics>> getMetrics();

  Future<ApiResult<String>> updateLocation({
    required double lat,
    required double lng,
    required bool isOnline,
  });
}
