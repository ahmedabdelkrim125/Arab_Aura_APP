import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/api_caller.dart';
import '../../feats/products/data/api/products_api.dart';
import '../../feats/products/data/logic/products_cubit.dart';
import '../../feats/products/data/repo/products_repo.dart';
import '../../feats/products/data/repo/products_repo_impl.dart';

void registerProductsDependencies(GetIt getIt) {
  getIt.registerLazySingleton<ProductsApi>(() => ProductsApi(getIt<Dio>()));
  getIt.registerLazySingleton<ProductsRepo>(
    () => ProductsRepoImpl(
      getIt<ProductsApi>(),
      getIt<Dio>(),
      getIt<ApiCaller>(),
    ),
  );
  getIt.registerFactory<ProductsCubit>(
    () => ProductsCubit(getIt<ProductsRepo>()),
  );
}
