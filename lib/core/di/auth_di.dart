import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../../core/network/api_caller.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../feats/auth/data/api/auth_api.dart';
import '../../feats/auth/data/logic/auth_cubit.dart';
import '../../feats/auth/data/repo/auth_repo.dart';
import '../../feats/auth/data/repo/auth_repo_impl.dart';

void registerAuthDependencies(GetIt getIt) {
  getIt.registerLazySingleton<AuthApi>(() => AuthApi(getIt<Dio>()));
  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(
      getIt<AuthApi>(),
      getIt<Dio>(),
      getIt<ApiCaller>(),
      getIt<SecureStorageService>(),
    ),
  );
  getIt.registerFactory<AuthCubit>(() => AuthCubit(getIt<AuthRepo>()));
}
