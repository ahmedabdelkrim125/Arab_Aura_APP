import 'package:dio/dio.dart';
import '../errors/error_handler.dart';
import '../errors/failure.dart';
import 'api_result.dart';
import 'network_info.dart';

class ApiCaller {
  ApiCaller(this._networkInfo);

  final NetworkInfo _networkInfo;

  Future<ApiResult<T>> call<T>(Future<T> Function() request) async {
    if (!await _networkInfo.isConnected) {
      return ApiFailure<T>(const Failure(type: FailureType.noInternet));
    }

    try {
      return ApiSuccess<T>(await request());
    } on DioException catch (error) {
      return ApiFailure<T>(ErrorHandler.fromDio(error));
    } catch (error) {
      return ApiFailure<T>(ErrorHandler.fromObject(error));
    }
  }
}
