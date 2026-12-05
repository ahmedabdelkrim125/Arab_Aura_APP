import 'package:dio/dio.dart';
import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../models/wallet_models.dart';
import 'wallet_repo.dart';

class WalletRepoImpl implements WalletRepo {
  WalletRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  WalletSummary _parse(dynamic data) {
    final root = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final inner = root['data'];
    return WalletSummary.fromJson(
      inner is Map<String, dynamic> ? inner : const <String, dynamic>{},
    );
  }

  @override
  Future<ApiResult<WalletSummary>> getMyWallet() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.myWallet);
      return _parse(res.data);
    });
  }

  @override
  Future<ApiResult<WalletSummary>> deposit({
    required num amount,
    required String paymentMethod,
    required String reference,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.walletDeposit,
        data: {
          'amount': amount,
          'paymentMethod': paymentMethod,
          'reference': reference.trim(),
        },
      );
      return _parse(res.data);
    });
  }

  @override
  Future<ApiResult<WalletSummary>> withdraw({
    required num amount,
    required String paymentMethod,
    required String accountDetail,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.walletWithdraw,
        data: {
          'amount': amount,
          'paymentMethod': paymentMethod,
          'accountDetail': accountDetail.trim(),
        },
      );
      return _parse(res.data);
    });
  }
}
