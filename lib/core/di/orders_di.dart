import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/api_caller.dart';
import '../../feats/orders/data/repo/mock_orders_repo.dart';
import '../../feats/orders/data/repo/orders_repo.dart';
import '../../feats/orders/data/repo/orders_repo_impl.dart';

/// Flip to `false` once the backend is ready to receive real orders from the
/// app. While `true`, "Place order" only simulates success and nothing is sent.
const bool useMockOrders = false;

void registerOrdersDependencies(GetIt getIt) {
  getIt.registerLazySingleton<OrdersRepo>(
    () => useMockOrders
        ? MockOrdersRepo()
        : OrdersRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
}
