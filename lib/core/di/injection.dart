import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../network/api_caller.dart';
import '../network/dio_factory.dart';
import '../network/network_info.dart';
import '../storage/secure_storage_service.dart';
import '../../feats/explore/explore_intent.dart';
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
  getIt.registerLazySingleton<ExploreIntent>(ExploreIntent.new);
}
