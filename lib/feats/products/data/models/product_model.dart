import '../../../../core/network/api_endpoints.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.price,
    required this.oldPrice,
    required this.stock,
    required this.imageUrl,
    required this.category,
    required this.brandName,
    required this.rating,
    required this.material,
    required this.sizes,
    required this.colors,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rating = _number(
      json['rating'] ?? json['averageRating'] ?? json['avgRating'],
    );
    return ProductModel(
      id: _text(json['_id'] ?? json['id']) ?? '',
      titleAr: _text(json['titleAr']) ?? _text(json['title'] ?? json['name']),
      titleEn: _text(json['titleEn']),
      descriptionAr:
          _text(json['descriptionAr']) ?? _text(json['description']),
      descriptionEn: _text(json['descriptionEn']),
      price: _number(json['price']) ?? 0,
      oldPrice: _number(json['oldPrice']),
      stock: _number(json['stock'])?.toInt(),
      imageUrl: _image(json),
      category: _text(json['category']),
      brandName: _text(json['brandName'] ?? json['brand']),
      rating: rating != null && rating > 0 ? rating : null,
      material: _text(json['material']),
      sizes: _textList(json['sizes']),
      colors: _textList(json['colors']),
    );
  }

  final String id;
  final String? titleAr;
  final String? titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final num price;
  final num? oldPrice;
  final int? stock;
  final String? imageUrl;
  final String? category;
  final String? brandName;
  final num? rating;
  final String? material;
  final List<String> sizes;
  final List<String> colors;

  String get heroTag => 'product-image-$id';

  String? description(bool isArabic) {
    return isArabic
        ? descriptionAr ?? descriptionEn
        : descriptionEn ?? descriptionAr;
  }

  ProductModel mergeWith(ProductModel other) {
    return ProductModel(
      id: other.id.isEmpty ? id : other.id,
      titleAr: other.titleAr ?? titleAr,
      titleEn: other.titleEn ?? titleEn,
      descriptionAr: other.descriptionAr ?? descriptionAr,
      descriptionEn: other.descriptionEn ?? descriptionEn,
      price: other.price > 0 ? other.price : price,
      oldPrice: other.oldPrice ?? oldPrice,
      stock: other.stock ?? stock,
      imageUrl: other.imageUrl ?? imageUrl,
      category: other.category ?? category,
      brandName: other.brandName ?? brandName,
      rating: other.rating ?? rating,
      material: other.material ?? material,
      sizes: other.sizes.isNotEmpty ? other.sizes : sizes,
      colors: other.colors.isNotEmpty ? other.colors : colors,
    );
  }

  String title(bool isArabic) {
    final preferred = isArabic ? titleAr : titleEn;
    final fallback = isArabic ? titleEn : titleAr;
    return preferred ?? fallback ?? '';
  }

  bool get hasDiscount {
    final old = oldPrice;
    return old != null && price > 0 && old > price;
  }

  int get discountPercent {
    final old = oldPrice;
    if (old == null || !hasDiscount) return 0;
    return (((old - price) / old) * 100).round();
  }

  bool get inStock => stock == null || stock! > 0;
}

String? _text(dynamic value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (value is Map) {
    return _text(
      value['name'] ??
          value['title'] ??
          value['label'] ??
          value['size'] ??
          value['url'],
    );
  }
  return null;
}

List<String> _textList(dynamic value) {
  if (value is! List) return const <String>[];
  return value.map(_text).whereType<String>().toList();
}

num? _number(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value);
  return null;
}

String? _image(Map<String, dynamic> json) {
  final images = json['images'];
  final first = images is List && images.isNotEmpty
      ? _text(images.first)
      : null;
  final raw =
      first ?? _text(json['image'] ?? json['imageUrl'] ?? json['thumbnail']);
  if (raw == null) return null;
  if (raw.startsWith('http')) return raw;
  final origin = Uri.parse(ApiEndpoints.baseUrl).origin;
  return raw.startsWith('/') ? '$origin$raw' : '$origin/$raw';
}
