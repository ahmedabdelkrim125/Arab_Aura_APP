import 'product_model.dart';

class ProductsResponse {
  const ProductsResponse({
    required this.items,
    required this.total,
    required this.totalPages,
  });

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final dataMap = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final rawList = <dynamic>[
      data,
      dataMap['products'],
      dataMap['items'],
      json['products'],
      json['items'],
    ].whereType<List<dynamic>>().firstOrNull;
    final items = (rawList ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList();
    final meta =
        <dynamic>[
          json['pagination'],
          json['meta'],
          dataMap['pagination'],
        ].whereType<Map<String, dynamic>>().firstOrNull ??
        const <String, dynamic>{};
    return ProductsResponse(
      items: items,
      total: _int(meta['total'] ?? json['total'] ?? dataMap['total']),
      totalPages: _int(
        meta['totalPages'] ??
            meta['pages'] ??
            json['totalPages'] ??
            json['pages'] ??
            dataMap['totalPages'],
      ),
    );
  }

  final List<ProductModel> items;
  final int? total;
  final int? totalPages;
}

int? _int(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
