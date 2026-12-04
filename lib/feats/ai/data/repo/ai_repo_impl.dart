import 'package:dio/dio.dart';
import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../models/ai_models.dart';
import 'ai_repo.dart';

class AiRepoImpl implements AiRepo {
  AiRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  Map<String, dynamic> _data(dynamic response) {
    final root = response is Map<String, dynamic>
        ? response
        : const <String, dynamic>{};
    final d = root['data'];
    return d is Map<String, dynamic> ? d : root;
  }

  @override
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
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.aiProductInsights,
        data: {
          'productTitle': productTitle,
          'title': productTitle,
          if (category != null) 'category': category,
          if (price != null) 'price': price,
          if (material != null) 'material': material,
          'height': height,
          'weight': weight,
          'age': age,
          'skinTone': skinTone,
          'fitPreference': fitPreference,
        },
      );
      return AiProductInsightsResult.fromJson(_data(res.data));
    });
  }

  @override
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
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.aiVirtualTryOn,
        data: {
          'productTitle': productTitle,
          'category': category,
          'price': price,
          'productImage': productImage,
          'height': height,
          'weight': weight,
          'skinTone': skinTone,
          'fitPreference': fitPreference,
          if (userPhotoBase64 != null && userPhotoBase64.isNotEmpty)
            'userPhotoBase64': userPhotoBase64,
        },
      );
      return AiVirtualTryOnResult.fromJson(_data(res.data));
    });
  }

  @override
  Future<ApiResult<String>> marketAssistant({
    required String query,
    String? storeName,
    String? city,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.aiMarketAssistant,
        data: {
          'query': query.trim(),
          if (storeName != null && storeName.isNotEmpty) 'storeName': storeName,
          if (city != null && city.isNotEmpty) 'city': city,
        },
      );
      final map = _data(res.data);
      return (map['reply'] ?? map['answer'] ?? '').toString();
    });
  }

  @override
  Future<ApiResult<AiPostResult>> generatePost({
    required String productName,
    required num price,
    String platform = 'instagram',
    String? brandName,
    String? category,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.aiGeneratePost,
        data: {
          'productName': productName,
          'title': productName,
          'price': price,
          'platform': platform,
          if (brandName != null) 'brandName': brandName,
          if (category != null) 'category': category,
        },
      );
      return AiPostResult.fromJson(_data(res.data));
    });
  }

  @override
  Future<ApiResult<AiRecognizeResult>> recognizeObject({
    String? imageBase64,
    String? imageUrl,
    String? categoryHint,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.aiRecognizeObject,
        data: {
          if (imageBase64 != null && imageBase64.isNotEmpty)
            'imageBase64': imageBase64,
          if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
          if (categoryHint != null && categoryHint.isNotEmpty)
            'categoryHint': categoryHint,
        },
      );
      return AiRecognizeResult.fromJson(_data(res.data));
    });
  }

  @override
  Future<ApiResult<AiDuplicateResult>> checkDuplicate({
    required String title,
    String? imageUrl,
    String? imageBase64,
    String? category,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.aiCheckDuplicate,
        data: {
          'title': title.trim(),
          if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
          if (imageBase64 != null && imageBase64.isNotEmpty)
            'imageBase64': imageBase64,
          if (category != null && category.isNotEmpty) 'category': category,
        },
      );
      return AiDuplicateResult.fromJson(_data(res.data));
    });
  }

  @override
  Future<ApiResult<AiModelMetrics>> getModelMetrics() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.aiModelMetrics);
      return AiModelMetrics.fromJson(_data(res.data));
    });
  }
}
