import '../../../../core/network/api_result.dart';
import '../models/ai_models.dart';

abstract interface class AiRepo {
  Future<ApiResult<AiProductInsightsResult>> getProductInsights({
    required String productTitle,
    required int height,
    required int weight,
    required int age,
    required String skinTone,
    required String fitPreference,
    String? category,
    num? price,
    String? material,
  });

  Future<ApiResult<AiVirtualTryOnResult>> virtualTryOn({
    required String productTitle,
    required String category,
    required num price,
    required String productImage,
    required int height,
    required int weight,
    required String skinTone,
    required String fitPreference,
    String? userPhotoBase64,
  });

  Future<ApiResult<String>> marketAssistant({
    required String query,
    String? storeName,
    String? city,
  });

  Future<ApiResult<AiPostResult>> generatePost({
    required String productName,
    required num price,
    String platform = 'instagram',
    String? brandName,
    String? category,
  });

  Future<ApiResult<AiRecognizeResult>> recognizeObject({
    String? imageBase64,
    String? imageUrl,
    String? categoryHint,
  });

  Future<ApiResult<AiDuplicateResult>> checkDuplicate({
    required String title,
    String? imageUrl,
    String? imageBase64,
    String? category,
  });

  Future<ApiResult<AiModelMetrics>> getModelMetrics();
}
