import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../network/api_caller.dart';
import '../network/dio_factory.dart';
import '../network/network_info.dart';
import '../storage/secure_storage_service.dart';
import '../../feats/admin/data/logic/admin_role_play_controller.dart';
import '../../feats/admin/data/repo/admin_repo.dart';
import '../../feats/admin/data/repo/admin_repo_impl.dart';
import '../../feats/ai/data/repo/ai_repo.dart';
import '../../feats/ai/data/repo/ai_repo_impl.dart';
import '../../feats/auth/data/repo/auth_repo.dart';
import '../../feats/cart/data/logic/cart_cubit.dart';
import '../../feats/collector/data/repo/collector_repo.dart';
import '../../feats/collector/data/repo/collector_repo_impl.dart';
import '../../feats/driver/data/repo/driver_repo.dart';
import '../../feats/driver/data/repo/driver_repo_impl.dart';
import '../../feats/explore/explore_intent.dart';
import '../../feats/map/data/geocoding_service.dart';
import '../../feats/map/data/route_service.dart';
import '../../feats/seller/data/repo/seller_repo.dart';
import '../../feats/seller/data/repo/seller_repo_impl.dart';
import '../../feats/wallet/data/repo/wallet_repo.dart';
import '../../feats/wallet/data/repo/wallet_repo_impl.dart';
import 'auth_di.dart';
import 'orders_di.dart';
import 'products_di.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => SecureStorageService.defaultStorage,
  );
  getIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(getIt<FlutterSecureStorage>()),
  );
  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(Connectivity()),
  );
  getIt.registerLazySingleton<ApiCaller>(() => ApiCaller(getIt<NetworkInfo>()));
  getIt.registerLazySingleton<Dio>(
    () => DioFactory.create(getIt<SecureStorageService>()),
  );

  registerAuthDependencies(getIt);
  registerProductsDependencies(getIt);
  registerOrdersDependencies(getIt);
  getIt.registerLazySingleton<AiRepo>(
    () => AiRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
  getIt.registerLazySingleton<WalletRepo>(
    () => WalletRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
  getIt.registerLazySingleton<SellerRepo>(
    () => SellerRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
  getIt.registerLazySingleton<CollectorRepo>(
    () => CollectorRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
  getIt.registerLazySingleton<DriverRepo>(
    () => DriverRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
  getIt.registerLazySingleton<AdminRepo>(
    () => AdminRepoImpl(getIt<Dio>(), getIt<ApiCaller>()),
  );
  getIt.registerLazySingleton<RouteService>(RouteService.new);
  getIt.registerLazySingleton<GeocodingService>(GeocodingService.new);
  getIt.registerLazySingleton<ExploreIntent>(ExploreIntent.new);
  getIt.registerLazySingleton<CartCubit>(() => CartCubit(getIt<AuthRepo>()));
  getIt.registerLazySingleton<AdminRolePlayController>(
    () => AdminRolePlayController(getIt<AuthRepo>()),
  );
}
