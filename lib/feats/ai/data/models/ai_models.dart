import '../../../products/data/models/product_model.dart';

class AiProductInsightsResult {
  const AiProductInsightsResult({
    required this.recommendedSize,
    required this.fitAdvice,
    required this.skinToneAdvice,
    required this.recommendedOutfit,
    required this.washCare,
    required this.ironCare,
    required this.maintenanceCare,
    required this.demandLevel,
    required this.trendGrowth,
  });

  factory AiProductInsightsResult.fromJson(Map<String, dynamic> json) {
    final fit = json['fitAdvisor'] as Map<String, dynamic>? ?? const {};
    final styling = json['styling'] as Map<String, dynamic>? ?? const {};
    final care = json['fabricCare'] as Map<String, dynamic>? ?? const {};
    final market = json['marketStats'] as Map<String, dynamic>? ?? const {};
    final outfitRaw = styling['recommendedOutfit'];
    final outfit = outfitRaw is List
        ? outfitRaw.map((e) => e.toString()).toList()
        : const <String>[];

    return AiProductInsightsResult(
      recommendedSize:
          (fit['recommendedSize'] ?? json['recommendedSize'] ?? 'L').toString(),
      fitAdvice: (fit['advice'] ?? json['styleTips'] ?? '').toString(),
      skinToneAdvice: (styling['skinToneAdvice'] ?? '').toString(),
      recommendedOutfit: outfit,
      washCare: (care['wash'] ?? '').toString(),
      ironCare: (care['iron'] ?? '').toString(),
      maintenanceCare: (care['maintenance'] ?? '').toString(),
      demandLevel: (market['demandLevel'] ?? '').toString(),
      trendGrowth: (market['trendGrowth'] ?? '').toString(),
    );
  }

  final String recommendedSize;
  final String fitAdvice;
  final String skinToneAdvice;
  final List<String> recommendedOutfit;
  final String washCare;
  final String ironCare;
  final String maintenanceCare;
  final String demandLevel;
  final String trendGrowth;
}

class AiOutfitPiece {
  const AiOutfitPiece({
    required this.title,
    required this.category,
    required this.price,
    required this.imageUrl,
  });

  factory AiOutfitPiece.fromJson(Map<String, dynamic> json) {
    return AiOutfitPiece(
      title: (json['titleAr'] ?? json['title'] ?? json['name'] ?? '')
          .toString(),
      category: (json['category'] ?? '').toString(),
      price: (json['price'] as num?) ?? 0,
      imageUrl: (json['image'] ?? json['imageUrl'] ?? '').toString(),
    );
  }

  final String title;
  final String category;
  final num price;
  final String imageUrl;
}

class AiVirtualTryOnResult {
  const AiVirtualTryOnResult({
    required this.fittedImageUrl,
    required this.fitScore,
    required this.recommendedSize,
    required this.sizeDetails,
    required this.bmi,
    required this.bmiCategory,
    required this.toneNameAr,
    required this.toneVerdictAr,
    required this.contrastRating,
    required this.completeOutfitLook,
    required this.deliveryNoteAr,
  });

  factory AiVirtualTryOnResult.fromJson(Map<String, dynamic> json) {
    final body = json['bodyMetrics'] as Map<String, dynamic>? ?? const {};
    final harmony =
        json['skinToneHarmony'] as Map<String, dynamic>? ?? const {};
    final rawLook = json['completeOutfitLook'];
    final look = rawLook is List
        ? rawLook
              .whereType<Map<String, dynamic>>()
              .map(AiOutfitPiece.fromJson)
              .toList()
        : const <AiOutfitPiece>[];

    return AiVirtualTryOnResult(
      fittedImageUrl: (json['fittedOutfitImage'] ?? '').toString(),
      fitScore: (json['fitScore'] ?? '95%').toString(),
      recommendedSize: (json['recommendedSize'] ?? 'L').toString(),
      sizeDetails: (json['sizeDetails'] ?? '').toString(),
      bmi: (body['bmi'] ?? '').toString(),
      bmiCategory: (body['bmiCategory'] ?? '').toString(),
      toneNameAr: (harmony['toneNameAr'] ?? '').toString(),
      toneVerdictAr: (harmony['verdictAr'] ?? '').toString(),
      contrastRating: (harmony['contrastRating'] ?? '').toString(),
      completeOutfitLook: look,
      deliveryNoteAr: (json['deliveryNoteAr'] ?? '').toString(),
    );
  }

  final String fittedImageUrl;
  final String fitScore;
  final String recommendedSize;
  final String sizeDetails;
  final String bmi;
  final String bmiCategory;
  final String toneNameAr;
  final String toneVerdictAr;
  final String contrastRating;
  final List<AiOutfitPiece> completeOutfitLook;
  final String deliveryNoteAr;
}

class AiRecognizeResult {
  const AiRecognizeResult({
    required this.objectName,
    required this.category,
    required this.categorySlug,
    required this.confidencePercent,
    required this.detectedLabels,
    required this.inferenceTimeMs,
    required this.relatedProducts,
  });

  factory AiRecognizeResult.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['detectedLabels'];
    final labels = rawLabels is List
        ? rawLabels.map((e) => e.toString()).toList()
        : const <String>[];
    final rawRelated = json['relatedProducts'] ?? json['matchingProducts'];
    final products = rawRelated is List
        ? rawRelated
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList()
        : const <ProductModel>[];

    return AiRecognizeResult(
      objectName: (json['objectName'] ?? json['label'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      categorySlug: (json['categorySlug'] ?? '').toString(),
      confidencePercent:
          (json['confidencePercent'] ??
                  '${(((json['confidence'] as num?) ?? 0.9) * 100).toStringAsFixed(1)}%')
              .toString(),
      detectedLabels: labels,
      inferenceTimeMs: ((json['inferenceTimeMs'] as num?) ?? 0).toInt(),
      relatedProducts: products,
    );
  }

  final String objectName;
  final String category;
  final String categorySlug;
  final String confidencePercent;
  final List<String> detectedLabels;
  final int inferenceTimeMs;
  final List<ProductModel> relatedProducts;
}

class AiDuplicateResult {
  const AiDuplicateResult({
    required this.hasPotentialDuplicate,
    required this.inferenceTimeMs,
    required this.matchesCount,
  });

  factory AiDuplicateResult.fromJson(Map<String, dynamic> json) {
    final dups = json['duplicates'] ?? json['matches'];
    final count = dups is List ? dups.length : 0;
    return AiDuplicateResult(
      hasPotentialDuplicate:
          json['hasPotentialDuplicate'] == true || json['isDuplicate'] == true,
      inferenceTimeMs: ((json['inferenceTimeMs'] as num?) ?? 0).toInt(),
      matchesCount: count,
    );
  }

  final bool hasPotentialDuplicate;
  final int inferenceTimeMs;
  final int matchesCount;
}

class AiPostResult {
  const AiPostResult({required this.postDraft, required this.hashtags});

  factory AiPostResult.fromJson(Map<String, dynamic> json) {
    final rawTags = json['suggestedHashtags'];
    return AiPostResult(
      postDraft: (json['postDraft'] ?? json['post'] ?? '').toString(),
      hashtags: rawTags is List
          ? rawTags.map((e) => e.toString()).toList()
          : const <String>[],
    );
  }

  final String postDraft;
  final List<String> hashtags;
}

class AiModelMetrics {
  const AiModelMetrics({
    required this.modelName,
    required this.accuracyPercent,
    required this.top3Percent,
    required this.macroF1Percent,
    required this.recall5Percent,
    required this.meanLatencyMs,
    required this.embeddingDim,
    required this.testSamples,
  });

  factory AiModelMetrics.fromJson(Map<String, dynamic> json) {
    final model = json['model'] as Map<String, dynamic>? ?? const {};
    final test = json['testMetrics'] as Map<String, dynamic>? ?? const {};
    final latency =
        json['inferenceLatency'] as Map<String, dynamic>? ?? const {};
    final visual =
        json['visualSimilarityMetrics'] as Map<String, dynamic>? ?? const {};
    final dataset = json['dataset'] as Map<String, dynamic>? ?? const {};

    return AiModelMetrics(
      modelName: (model['name'] ?? 'ResNet-50').toString(),
      accuracyPercent:
          (test['accuracyPercent'] ?? json['accuracy'] ?? 0) as num,
      top3Percent: (test['top3AccuracyPercent'] ?? 0) as num,
      macroF1Percent: (test['macroF1Percent'] ?? json['f1'] ?? 0) as num,
      recall5Percent: (((visual['top5VisualSearchRecall'] as num?) ?? 0) * 100),
      meanLatencyMs: (latency['meanMs'] ?? 0) as num,
      embeddingDim: ((model['embeddingDim'] as num?) ?? 2048).toInt(),
      testSamples: ((dataset['unseenTestSamples'] as num?) ?? 0).toInt(),
    );
  }

  final String modelName;
  final num accuracyPercent;
  final num top3Percent;
  final num macroF1Percent;
  final num recall5Percent;
  final num meanLatencyMs;
  final int embeddingDim;
  final int testSamples;
}
