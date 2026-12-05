import '../../../../core/network/api_result.dart';
import '../models/wallet_models.dart';

abstract interface class WalletRepo {
  Future<ApiResult<WalletSummary>> getMyWallet();

  Future<ApiResult<WalletSummary>> deposit({
    required num amount,
    required String paymentMethod,
    required String reference,
  });

  Future<ApiResult<WalletSummary>> withdraw({
    required num amount,
    required String paymentMethod,
    required String accountDetail,
  });
}
